<#
.SYNOPSIS
    Bump the CalVer version: (vYYYY.MM.DD.[Revision]).
.DESCRIPTION
    This script bumps the CalVer version in a VERSION file and replaces all
    occurrences in specified files/directories. If an error occurs during the
    process, all modified files are reverted to their original state.
.EXAMPLE
    .\bump-calver.ps1 [PATH]...
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

param(
    [Parameter(Mandatory=$true, Position=0, ValueFromPipeline=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Targets
)

$ErrorActionPreference = "Stop"

$VersionPath = "VERSION"

if (-not (Test-Path $VersionPath -PathType Leaf)) {
    Write-Error "'$VersionPath' file not found."
}

$OldVersion = [System.IO.File]::ReadAllText($VersionPath).Trim()
if ($OldVersion -notmatch "^v[0-9]{4}\.[0-9]{2}\.[0-9]{2}(\.[0-9]+)?$") {
    Write-Error "'$OldVersion' does not match the expected CalVer format."
}

$NewVersion = "v$(Get-Date -Format 'yyyy.MM.dd')"
if ($OldVersion -eq $NewVersion) {
    $NewVersion = "$NewVersion.1"
} elseif ($OldVersion -match "^$([regex]::Escape($NewVersion))\.(\d+)$") {
    $rev = [int]$Matches[1] + 1
    $NewVersion = "$NewVersion.$rev"
}

Write-Host "Bumping version from '$OldVersion' to '$NewVersion'..." -ForegroundColor Cyan

$Backups = @{}

try {
    $regex = [regex]::Escape($OldVersion)
    $encoding = [System.Text.UTF8Encoding]::new($false)

    foreach ($Target in $Targets) {
        if (-not (Test-Path $Target)) {
            Write-Warning "'$Target' does not exist. Skipping."
            continue
        }

        $files = Get-ChildItem $Target -Recurse -File

        foreach ($f in $files) {
            # skipping .git directory, just in case :3
            if ($f.FullName -match "[\\/]\.git[\\/]") { continue }

            $path = $f.FullName
            $content = [System.IO.File]::ReadAllText($path, $encoding)

            if ($content -match $regex) {
                $Backups[$path] = $content
                $replaced = $content -replace $regex, $NewVersion
                [System.IO.File]::WriteAllText($path, $replaced, $encoding)

                Write-Host " Updated: $path" -ForegroundColor Green
            }
        }

        $Backups[$VersionPath] = $OldVersion
        [System.IO.File]::WriteAllText($VersionPath, $NewVersion, $encoding)
    }

    Write-Host "Successfully updated from '$OldVersion' to '$NewVersion'" -ForegroundColor Green
} catch {
    Write-Host "`nAn error occurred. Initiating rollback..." -ForegroundColor Yellow

    $rollbackFailed = $false

    foreach ($path in $Backups.Keys) {
        try {
            [System.IO.File]::WriteAllText($path, $Backups[$path], $encoding)
            Write-Host " Reverted: '$path'" -ForegroundColor DarkYellow
        } catch {
            Write-Error " Failed to revert '$path'. It may be in an inconsistent state. Error: $_"
            $rollbackFailed = $true
        }
    }

    if ($rollbackFailed) {
        Write-Error "Update failed, and some files could not be successfully reverted. Original error: $_"
    } else {
        Write-Error "Update failed. All modified files were successfully reverted to '$OldVersion'. Original error: $_"
    }
}

<#
.SYNOPSIS
    Marks a script as executable (+x) in the Git index.
.DESCRIPTION
    Because Windows does not natively support Unix executable permissions, this
    script updates the Git index directly to ensure the file is executable when
    pushed to the remote server.

    This script only affects files tracked within the current repository where
    the script is run.
.EXAMPLE
    .\make-exec.ps1 [PATH]...
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

param(
    [Parameter(Mandatory=$true, Position=0, ValueFromPipeline=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Targets
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command "git" -ErrorAction SilentlyContinue)) {
    Write-Error "'git' is not installed or not in PATH."
}

try {
    foreach ($Target in $Targets) {
        if (-not (Test-Path -LiteralPath $Target)) {
            Write-Warning "'$Target' does not exist. Skipping."
            continue
        }

        $files = Get-ChildItem -LiteralPath $Target -Recurse -File |
                 Where-Object { $_.Extension -eq '.sh' }

        foreach ($f in $files) {
            $path = $f.Fullname

            git ls-files --error-unmatch $path *>$null
            $istracked = $LASTEXITCODE -eq 0

            if ($istracked) {
                git update-index --chmod=+x $path *>$null

                if ($LASTEXITCODE -eq 0) {
                    Write-Host "Updated: '$path' is now executable in the Git index." -ForegroundColor Green
                } else {
                    Write-Warning "Failed to update Git index for '$path'."
                }
            } else {
                Write-Host "Skipped: '$path' (not tracked by Git)." -ForegroundColor DarkGrey
            }
        }
    }

    Write-Host "Done!" -ForegroundColor Green
} catch {
    Write-Error "A fatal error occurred: $_"
}

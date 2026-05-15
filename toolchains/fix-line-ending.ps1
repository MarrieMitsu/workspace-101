<#
.SYNOPSIS
    Fixes line endings for script files (.ps1, .bat, .sh).
.DESCRIPTION
    This script scans target path. Converts .sh files to Unix (LF) line endings.
    Converts .ps1 and .bat files to Windows (CRLF) line endings.
.EXAMPLE
    .\fix-line-ending.ps1 [PATH]...
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

param(
    [Parameter(Mandatory=$true, Position=0, ValueFromPipeline=$true, ValueFromRemainingArguments=$true)]
    [string[]]$Targets
)

$ErrorActionPreference = "Stop"

try {
    $encoding = [System.Text.UTF8Encoding]::new($false)

    foreach ($Target in $Targets) {
        if (-not (Test-Path -LiteralPath $Target)) {
            Write-Warning "'$Target' does not exist. Skipping."
            continue
        }

        $files = Get-ChildItem -LiteralPath $Target -Recurse -File |
                 Where-Object { $_.Extension -match '^\.(ps1|bat|sh)$' }

        foreach ($f in $files) {
            try {
                $path = $f.Fullname
                $content = [System.IO.File]::ReadAllText($path)
                $normalized = $content -replace "`r`n?", "`n"

                if ($f.Extension -match '^\.(ps1|bat)$') {
                    $replaced = $normalized -replace "`n", "`r`n"
                    [System.IO.File]::WriteAllText($path, $replaced, $encoding)

                    Write-Host "Fixed to CRLF: $path" -ForegroundColor Green
                } elseif ($f.Extension -eq '.sh') {
                    [System.IO.File]::WriteAllText($path, $normalized, $encoding)

                    Write-Host "Fixed to LF: $path" -ForegroundColor Green
                }
            } catch {
                Write-Error "Failed to process file '$path'. Error: $_"
            }
        }
    }

    Write-Host "Done!" -ForegroundColor Green
} catch {
    Write-Error "A fatal error occurred: $_"
}

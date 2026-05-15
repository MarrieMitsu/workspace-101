<#
.SYNOPSIS
    Cleanup artifacts.
.DESCRIPTION
    Cleanup artifacts.
.EXAMPLE
    .\clean.ps1
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

$ErrorActionPreference = "Stop"

function Clean {
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string[]]$Path
    )

    if (Test-Path $Path) {
        Remove-Item $Path -Force -Recurse
    }
}

Clean "./www"
Clean "./assets/workspace-101.pdf"

<#
.SYNOPSIS
    Retrieve powershell syntax file.
.DESCRIPTION
    This script retrieve powershell syntax file from official PowerShell Package
    for Sublime Text.
.EXAMPLE
    .\get-ps1-syntax.ps1
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

$ErrorActionPreference = "Stop"

$Identifier = "PowerShell.sublime-syntax"
$Tags = "6.1.0"
$Source = "https://raw.githubusercontent.com/SublimeText/PowerShell/refs/tags/$Tags"
$Destination = "assets/$Identifier"

$Syntax = "$Source/$Identifier"
$License = "$Source/LICENSE.txt"

Write-Host "Retrieve: $Identifier..." -ForegroundColor Cyan

if (-not (Test-Path -Path $Destination)) {
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
}

try {
    Invoke-WebRequest -Uri $Syntax -OutFile "$Destination/$Identifier" -UseBasicParsing
    Invoke-WebRequest -Uri $License -OutFile "$Destination/LICENSE.txt" -UseBasicParsing
} catch {
    Write-Error "Failed to retrieve '$Identifier'."
}

Write-Host "Done!" -ForegroundColor Green

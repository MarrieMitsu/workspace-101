<#
.SYNOPSIS
    Generates an opinionated workspace directory structure.
.DESCRIPTION
    This script creates a directory structure for projects based on the
    workspace-101 guidelines.
.EXAMPLE
    .\init.ps1 -WorkspaceName "my-project"
.EXAMPLE
    Invoke-Expression "& { $(Invoke-RestMethod 'https://raw.githubusercontent.com/MarrieMitsu/workspace-101/refs/tags/v2026.05.16/install/init.ps1') } -WorkspaceName custom-name"
.NOTES
    Author: MarrieMitsu
    Version: v2026.05.16

#>

param (
    [string]$WorkspaceName = "workspace-101"
)

$ErrorActionPreference = "Stop"

$Tags = "v2026.05.16"
$Source = "https://github.com/MarrieMitsu/workspace-101/releases/download/$Tags"

$WS101 = "$Source/workspace-101.pdf"

if ($WorkspaceName -match "[/\\]" -or $WorkspaceName -match "\.\.") {
    Write-Error "Invalid workspace name. Do not use slashes or '..'"
    exit 1
}

if (Test-Path $WorkspaceName -PathType Container) {
    Write-Error "Directory '$WorkspaceName' already exists."
    exit 1
}

Write-Host "Initializing workspace: $WorkspaceName..." -ForegroundColor Cyan

$directories = @(
    "$WorkspaceName/.archive",
    "$WorkspaceName/.home/assets",
    "$WorkspaceName/.home/docs",
    "$WorkspaceName/.home/meeting-notes",
    "$WorkspaceName/.home/templates/YYYYMMDD_template/assets",
    "$WorkspaceName/.home/templates/YYYYMMDD_template/dist",
    "$WorkspaceName/.home/templates/YYYYMMDD_template/src",
    "$WorkspaceName/.tmp"
)

foreach ($dir in $directories) {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
}

New-Item -ItemType File -Force -Path "$WorkspaceName/.home/templates/YYYYMMDD_template/README.txt" | Out-Null

try {
    Invoke-WebRequest -Uri $WS101 -OutFile "$WorkspaceName/workspace-101.pdf" -UseBasicParsing
} catch {
    Write-Warning "Failed to retrieve 'workspace-101.pdf'. Skipping."
}

Write-Host "Done! $WorkspaceName created." -ForegroundColor Green

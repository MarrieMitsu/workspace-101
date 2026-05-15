<#
.SYNOPSIS
    Publish new document version.
.DESCRIPTION
    This script generates and publishes artifacts for new releases.
.EXAMPLE
    .\publish.ps1
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

$ErrorActionPreference = "Stop"

if (-not (Get-Command "git" -ErrorAction SilentlyContinue)) {
    Write-Error "'git' is not installed or not in PATH."
}

if (-not (Get-Command "git-cliff" -ErrorAction SilentlyContinue)) {
    Write-Error "'git-cliff' is not installed or not in PATH."
}

if (-not (Get-Command "gh" -ErrorAction SilentlyContinue)) {
    Write-Error "'gh' is not installed or not in PATH."
}

$AssetPath = "assets/workspace-101.pdf"
if (-not (Test-Path $AssetPath -PathType Leaf)) {
    Write-Error "'$AssetPath' file not found."
}

$VersionPath = "VERSION"
if (-not (Test-Path $VersionPath -PathType Leaf)) {
    Write-Error "'$VersionPath' file not found."
}
$Version = [System.IO.File]::ReadAllText($VersionPath).Trim()

Write-Host "Publishing..." -ForegroundColor Cyan

git-cliff --tag $Version --output "CHANGELOG.md"
Write-Host " 'CHANGELOG.md' generated." -ForegroundColor Cyan

git-cliff --tag $Version --strip all --output "release-notes.md"
Write-Host " 'release-notes.md' generated." -ForegroundColor Cyan

git add CHANGELOG.md
git commit -S -s -m "chore(release): prepare for $Version"
git push origin main

git tag -s $Version -m "Release $Version"
git push origin $Version
Write-Host " tag '$Version' pushed upstream." -ForegroundColor Cyan

gh release create $Version -F "release-notes.md" $AssetPath

Write-Host " cleanup..." -ForegroundColor Cyan
Remove-Item "release-notes.md"

Write-Host "Done!" -ForegroundColor Green

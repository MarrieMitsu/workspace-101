<#
.SYNOPSIS
    Build Workspace-101 website.
.DESCRIPTION
    This script automates the build process for the Workspace-101 website.
.EXAMPLE
    .\build-website.ps1
.NOTES
    Author: MarrieMitsu
    Version: v0.1.0
#>

$ErrorActionPreference = "Stop"

$Encoding = [System.Text.UTF8Encoding]::new($false)
$Outdir = "./www"

function Copy-Asset {
    param(
        [Parameter(Mandatory=$true)]
        [string]$Source,

        [Parameter(Mandatory=$true)]
        [string]$Target
    )

    if (-not (Test-Path -Path $Source)) {
        throw "Path '$Source' does not exist."
    }

    if (-not (Test-Path -Path $Target)) {
        $null = New-Item -ItemType Directory -Path $Target -Force
    }

    if (Test-Path -Path $Source -PathType Leaf) {
        Copy-Item -Path $Source -Destination $Target -Force
    } elseif (Test-Path -Path $Source -PathType Container) {
        Copy-Item -Path $Source -Destination $Target -Recurse -Force
    }

    Write-Host " '$Source' copied to '$Target'" -Foreground Cyan

}

if (-not (Get-Command "typst" -ErrorAction SilentlyContinue)) {
    Write-Error "'typst' is not installed or not in PATH."
}

# if (-not (Test-path Env:WS_CNAME)) {
#     Write-Error "'WS_CNAME' environment variable is not set."
# }

Write-Host "Building website..." -Foreground Cyan

$null = New-Item -ItemType Directory -Force -Path $Outdir

# try {
#     $cname = $env:WS_CNAME
#     [System.IO.File]::WriteAllText("$Outdir/CNAME", $cname, $Encoding)
#     Write-Host " 'CNAME' file created." -Foreground Cyan
# } catch {
#     Write-Error "Failed to write '$cname'. Details: $_"
# }

try {
    $typstfile = "./website.typ"

    if (-not (Test-Path $typstfile -PathType Leaf)) {
        throw "'$typstfile' file not found."
    }

    typst compile --features html $typstfile "$Outdir/index.html"

    if ($LASTEXITCODE -ne 0) {
        throw "Typst CLI exited with code $LASTEXITCODE."
    }

    Write-Host " '$typstfile' compiled into '$Outdir/index.html'." -Foreground Cyan
} catch {
    Write-Error "Failed to compile $typstfile. Details: $_"
}

try {
    Copy-Asset "./assets/style.css" $Outdir
    Copy-Asset "./assets/favicon.svg" $Outdir
    Copy-Asset "./assets/banner.webp" "$Outdir/images"
    Copy-Asset "./assets/fonts/Iosevka_Charon/*.woff2" "$Outdir/fonts"
    Copy-Asset "./assets/fonts/Iosevka_Charon_Mono/*.woff2" "$Outdir/fonts"
} catch {
    Write-Error "Failed to copy assets. Details: $_"
}

try {
    $htmlContent = [System.IO.File]::ReadAllText("$Outdir/index.html")

    $head = "  <link rel=`"icon`" type=`"image/svg`" href=`"favicon.svg`">`n    <link rel=`"stylesheet`" href=`"style.css`">"
    $htmlContent = $htmlContent -replace '</head>', "$head`n  </head>"

    $banner = '<img src="images/banner.webp" alt="banner.webp" />'
    $htmlContent = $htmlContent -replace '{{banner}}', "$banner"

    [System.IO.File]::WriteAllText("$Outdir/index.html", $htmlContent, $Encoding)

    Write-Host " '$Outdir/index.html' file modified." -Foreground Cyan
} catch {
    Write-Error "Failed to inject '$injectContent' into the HTML file."
}

Write-Host "Done!" -Foreground Green

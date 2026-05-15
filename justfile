set shell := ["sh", "-c"]
set windows-shell := ["powershell.exe", "-NoProfile", "-Command"]

os := os()
ext := if os == "windows" { ".ps1" } else { ".sh" }

@default:
    just --list

@get-ps1-syntax:
    ./toolchains/get-ps1-syntax{{ext}}

@fix-line-ending:
    ./toolchains/fix-line-ending{{ext}} "./install" "./toolchains"

@make-exec:
    ./toolchains/make-exec{{ext}} "./install" "./toolchains"

@build-pdf:
    typst compile ./workspace-101.typ  ./assets/workspace-101.pdf

@build-website:
    ./toolchains/build-website{{ext}}

@bump-calver:
    ./toolchains/bump-calver{{ext}} workspace-101.md install

@clean:
    ./toolchains/clean{{ext}}

@check:
    typos ./README.md ./install/ ./workspace-101.md ./workspace-101.typ ./website.typ

@format:
    just fix-line-ending
    just make-exec

@build:
    just build-pdf
    just build-website

@deploy:
    wrangler pages deploy ./www

@publish:
    ./toolchains/publish{{ext}}

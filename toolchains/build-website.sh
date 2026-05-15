#!/usr/bin/env bash
# ==============================================================================
# Script Name: build-website.sh
# Description: Build Workspace-101 website.
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./build-website.sh
# ==============================================================================

set -euo pipefail

OUTDIR="./www"

copyasset() {
    if [[ $# -lt 2 ]]; then
        echo "Error: Requires at least a source and a target." >&2 
        return 1
    fi

    local sources=("${@:1:$#-1}")
    local target="${@: -1}"

    if [[ ! -d "$target" ]]; then
        mkdir -p "$target"
    fi

    for source in "${sources[@]}";do
        if [[ ! -e "$source" ]]; then
            echo "Warning: Path '$source' does not exist. Skipping." >&2
            continue
        fi

        if [[ -d "$source" ]]; then
            if [[ "$source" == */ ]]; then
                cp -Rf "${source}." "$target"
            else
                cp -Rf "$source" "$target"
            fi
        else
            cp -f "$source" "$target"
        fi

        echo " '$source' copied to '$target'"
    done
}

if ! command -v typst &> /dev/null; then
    echo "Error: 'typst' is not installed or not in PATH." >&2
    exit 1
fi

# if [[ -z "${WS_CNAME:-}" ]];then
#     echo "Error: 'WS_CNAME' environment variable is not set." >&2
#     exit 1
# fi

echo "Building website..."

mkdir -p "$OUTDIR"

# printf "%s\n" "$WS_CNAME" > "$OUTDIR/CNAME"
# echo " 'CNAME' file created."

TYPST_FILE="./website.typ"
if [[ ! -f "$TYPST_FILE" ]]; then
    echo "Error: '$TYPST_FILE' file not found." >&2
    exit 1
fi
typst compile --features html "$TYPST_FILE" "$OUTDIR/index.html"
echo " '$TYPST_FILE' compiled into '$OUTDIR/index.html'."

copyasset "./assets/style.css" "$OUTDIR"
copyasset "./assets/favicon.svg" "$OUTDIR"
copyasset "./assets/banner.webp" "$OUTDIR/images"
copyasset ./assets/fonts/Iosevka_Charon/*.woff2 "$OUTDIR/fonts"
copyasset ./assets/fonts/Iosevka_Charon_Mono/*.woff2 "$OUTDIR/fonts"

TMP_FILE=$(mktemp)
HEAD="<link rel=\"icon\" type=\"image/svg\" href=\"favicon.svg\">\n    <link rel=\"stylesheet\" href=\"style.css\">"
awk -v inject="$HEAD" '{
    if (tolower($0) ~ /<\/head>/) {
        sub(/<\/head>/, "  " inject "\n  </head>", $0)
    }
    print $0
}' "$OUTDIR/index.html" > "$TMP_FILE"
cat "$TMP_FILE" > "$OUTDIR/index.html"

BANNER='<img src="images/banner.webp" alt="banner.webp" />'
awk -v inject="$BANNER" '{
    if (tolower($0) ~ /{{banner}}/) {
        sub(/{{banner}}/, inject, $0)
    }
    print $0
}' "$OUTDIR/index.html" > "$TMP_FILE"
cat "$TMP_FILE" > "$OUTDIR/index.html"

rm -f "$TMP_FILE"
echo " '$OUTDIR/index.html' file modified."

echo "Done!"

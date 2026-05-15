#!/usr/bin/env bash
# ==============================================================================
# Script Name: get-ps1-syntax.sh
# Description: Retrieve powershell syntax file.
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./get-ps1-syntax.sh
# ==============================================================================

set -euo pipefail

IDENTIFIER="PowerShell.sublime-syntax"
TAGS="6.1.0"
SOURCE="https://raw.githubusercontent.com/SublimeText/PowerShell/refs/tags/$TAGS"
DESTINATION="assets/$IDENTIFIER"

SYNTAX="$SOURCE/$IDENTIFIER"
LICENSE="$SOURCE/LICENSE.txt"

echo "Retrieve: $IDENTIFIER..."

mkdir -p "$DESTINATION"

download_file() {
    local src="$1"
    local dest="$2"

    if command -v curl >/dev/null 2>&1; then
        curl -sSLf "$src" -o "$dest"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$dest" "$src"
    else
        echo "Error: Neither 'curl' nor 'wget' found in PATH." >&2
        return 1
    fi
}

if ! download_file "$SYNTAX" "$DESTINATION/$IDENTIFIER" ||
   ! download_file "$LICENSE" "$DESTINATION/LICENSE.txt"
then
    echo "Error: Failed to retrieve '$IDENTIFIER'" >&2
    exit 1
fi

echo "Done!"

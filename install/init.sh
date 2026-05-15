#!/usr/bin/env bash
# ==============================================================================
# Script Name: init.sh
# Description: Generates an opinionated workspace directory structure.
# Author:      MarrieMitsu
# Version:     v2026.05.16
# Usage:       ./init.sh [workspace_name]
#              curl -sSL https://raw.githubusercontent.com/MarrieMitsu/workspace-101/refs/tags/v2026.05.16/install/init.sh | bash -s -- [workspace_name]
# ==============================================================================

set -euo pipefail

WORKSPACE_NAME="${1:-workspace-101}"
TAGS="v2026.05.16"
SOURCE="https://github.com/MarrieMitsu/workspace-101/releases/download/$TAGS"

WS101="$SOURCE/workspace-101.pdf"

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

if [[ "$WORKSPACE_NAME" == *"/"* ]] || [[ "$WORKSPACE_NAME" == *"\\"* ]] || [[ "$WORKSPACE_NAME" == *".."* ]]; then
    echo "Error: Invalid workspace name. Do not use slashes or '..'" >&2
    exit 1
fi

if [[ -d "$WORKSPACE_NAME" ]]; then
    echo "Error: Directory '$WORKSPACE_NAME' already exists." >&2
    exit 1
fi

echo "Initializing workspace: $WORKSPACE_NAME..."

mkdir -p "$WORKSPACE_NAME/.archive"
mkdir -p "$WORKSPACE_NAME/.home/assets"
mkdir -p "$WORKSPACE_NAME/.home/docs"
mkdir -p "$WORKSPACE_NAME/.home/meeting-notes"
mkdir -p "$WORKSPACE_NAME/.home/templates/YYYYMMDD_template/assets"
mkdir -p "$WORKSPACE_NAME/.home/templates/YYYYMMDD_template/dist"
mkdir -p "$WORKSPACE_NAME/.home/templates/YYYYMMDD_template/src"
mkdir -p "$WORKSPACE_NAME/.tmp"

touch "$WORKSPACE_NAME/.home/templates/YYYYMMDD_template/README.txt"

if ! download_file "$WS101" "$WORKSPACE_NAME/workspace-101.pdf"
then
    echo "Warning: Failed to retrieve 'workspace-101.pdf'. Skipping." >&2
fi

echo "Done! $WORKSPACE_NAME created."

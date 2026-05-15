#!/usr/bin/env bash
# ==============================================================================
# Script Name: fix-line-ending.sh
# Description: Fixes line endings for script files (.ps1, .bat, .sh).
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./fix-line-ending.sh [PATH]...
# ==============================================================================

set -euo pipefail

if [[ "$#" -eq 0 ]]; then
    echo "Usage: $0 [PATH]..." >&2
    exit 1
fi

for TARGET in "$@"; do
    if [[ ! -e "$TARGET" ]]; then
        echo "Warning: '$TARGET' does not exist. Skipping." >&2
        continue
    fi

    while IFS= read -r -d '' file; do
        TMP_FILE=$(mktemp)

        if [[ "$file" == *.ps1 || "$file" == *.bat ]]; then
            awk '{ sub(/\r$/, ""); printf "%s\r\n", $0 }' "$file" > "$TMP_FILE"
            echo "Fixed to CRLF: $file"
        elif [[ "$file" == *.sh ]]; then
            tr -d '\r' < "$file" > "$TMP_FILE"
            echo "Fixed to LF: $file"
        fi

        cat "$TMP_FILE" > "$file"
        rm -f "$TMP_FILE"
    done < <(find "$TARGET" -type f \( -name "*.ps1" -o -name "*.bat" -o -name "*.sh" \) -print0)
done

echo "Done!"

#!/usr/bin/env bash
# ==============================================================================
# Script Name: make-exec.sh
# Description: Marks a script as executable (+x) and update it in the Git index.
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./make-exec.sh [PATH]...
# ==============================================================================

set -euo pipefail

if [[ "$#" -eq 0 ]]; then
    echo "Usage: $0 [PATH]..." >&2
    exit 1
fi

if ! command -v git &> /dev/null; then
    echo "Error: 'git' is not installed or not in PATH." >&2
    exit 1
fi

for TARGET in "$@"; do
    if [[ ! -d "$TARGET" ]]; then
        echo "Warning: '$TARGET' does not exist. Skipping." >&2
        continue
    fi

    while IFS= read -r -d '' file; do
        chmod +x "$file"

        if git ls-files --error-unmatch "$file" >/dev/null 2>&1; then
            if git update-index --chmod=+x "$file" >/dev/null 2>&1; then
                echo "Updated: '$file' is now executable in the Git index."
            else
                echo "Warning: Failed to update Git index for '$file'." >&2
            fi
        else
            echo "Skipped: '$file' is now executable, but not tracked by Git."
        fi
    done < <(find "$TARGET" -type f -name "*.sh" -print0)
done

echo "Done!"

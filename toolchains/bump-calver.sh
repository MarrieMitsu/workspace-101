#!/usr/bin/env bash
# ==============================================================================
# Script Name: bump-calver.sh
# Description: Bump the CalVer version: (vYYYY.MM.DD.[Revision]).
#              If an error occurs during the process, all modified files are
#              reverted to their original state.
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./bump-calver.sh [PATH]...
# ==============================================================================

set -euo pipefail

VERSION_PATH="VERSION"

if [[ "$#" -eq 0 ]]; then
    echo "Usage: $0 [PATH]..." >&2
    exit 1
fi

if [[ ! -f "$VERSION_PATH" ]]; then
    echo "Error: '$VERSION_PATH' file not found." >&2
    exit 1
fi

OLD_VERSION=$(tr -d '[:space:]' < "$VERSION_PATH")
if [[ ! "$OLD_VERSION" =~ ^v[0-9]{4}\.[0-9]{2}\.[0-9]{2}(\.[0-9]+)?$ ]]; then
    echo "Error: '$OLD_VERSION' does not match the expected CalVer format." >&2
    exit 1
fi

NEW_VERSION="v$(date +%Y.%m.%d)"
if [[ "$OLD_VERSION" == "$NEW_VERSION" ]]; then
    NEW_VERSION="${NEW_VERSION}.1"
elif [[ "$OLD_VERSION" =~ ^${NEW_VERSION}\.([0-9]+)$ ]]; then
    REV="${BASH_REMATCH[1]}"
    NEW_VERSION="${NEW_VERSION}.$((REV + 1))"
fi

echo "Bumping version from '$OLD_VERSION' to '$NEW_VERSION'..."

BACKUP_DIR=$(mktemp -d)
RESTORE_LOG="$BACKUP_DIR/restore.log"
SUCCESS=0
ROLLBACK_FAILED=0

backup() {
    local file="$1"
    local flatname="${file//\//_}"
    local backup_file=$(mktemp "$BACKUP_DIR/${flatname}_XXXXXX")

    cat "$file" > "$backup_file"
    printf "%s\t%s\n" "$backup_file" "$file" >> "$RESTORE_LOG"
}

cleanup() {
    if [[ $SUCCESS -eq 0 ]]; then
        echo -e "\nAn error occurred. Initiating rollback..." >&2

        if [[ -f "$RESTORE_LOG" ]]; then
            while IFS=$'\t' read -r backup original; do
                if [[ -f "$backup" && -f "$original" ]]; then 
                    cat "$backup" > "$original"
                    echo " Reverted: '$original'."
                else
                    echo " Failed to revert '$original'. It may be in an inconsistent state." >&2
                    ROLLBACK_FAILED=1
                fi
            done < "$RESTORE_LOG"
        fi

        if [[ $ROLLBACK_FAILED -eq 1 ]]; then
            echo "Update failed, and some files could not be successfully reverted." >&2
        else
            echo "Update failed. All modified files were successfully reverted to '$OLD_VERSION'." >&2
        fi
    fi

    rm -rf "$BACKUP_DIR"
}

trap cleanup EXIT

replace_in_file() {
    local file="$1"

    if [[ -f "$file" && -w "$file" ]]; then
        if grep -q "$OLD_VERSION" "$file"; then
            backup "$file"

            local tmp_file=$(mktemp)

            awk -v old="$OLD_VERSION" -v new="$NEW_VERSION" '{
                gsub(old, new); print
            }' "$file" > "$tmp_file"

            cat "$tmp_file" > "$file"
            rm -f "$tmp_file"

            echo " Updated: $file"
        fi
    fi
}

backup "$VERSION_PATH"

for TARGET in "$@"; do
    if [[ ! -e "$TARGET" ]]; then
        echo "Warning: '$TARGET' does not exist. Skipping." >&2
        continue
    fi

    if [[ -d "$TARGET" ]]; then
        while IFS= read -r -d '' file; do
            replace_in_file "$file"
        done < <(find "$TARGET" -type d -name ".git" -prune -o -type f -print0)
    elif [[ -f "$TARGET" ]]; then
        replace_in_file "$TARGET"
    fi
done

echo "$NEW_VERSION" > "$VERSION_PATH"

SUCCESS=1
echo "Successfully updated from '$OLD_VERSION' to '$NEW_VERSION'"

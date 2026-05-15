#!/usr/bin/env bash
# ==============================================================================
# Script Name: publish.sh
# Description: Publish new document version.
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./publish.sh
# ==============================================================================

set -euo pipefail

if ! command -v git &> /dev/null; then
    echo "Error: 'git' is not installed or not in PATH." >&2
    exit 1
fi

if ! command -v git-cliff &> /dev/null; then
    echo "Error: 'git-cliff' is not installed or not in PATH." >&2
    exit 1
fi

if ! command -v gh &> /dev/null; then
    echo "Error: 'gh' is not installed or not in PATH." >&2
    exit 1
fi

ASSET_PATH="assets/workspace-101.pdf"
if [[ ! -f "$ASSET_PATH" ]]; then
    echo "Error: '$ASSET_PATH' file not found." >&2
    exit 1
fi

VERSION_PATH="VERSION"
if [[ ! -f "$VERSION_PATH" ]]; then
    echo "Error: '$VERSION_PATH' file not found." >&2
    exit 1
fi
VERSION=$(tr -d '[:space:]' < "$VERSION_PATH")

echo "Publishing..."

git-cliff --tag "$VERSION" --output "CHANGELOG.md"
echo " 'CHANGELOG.md' generated."

git-cliff --tag "$VERSION" --strip all --output "release-notes.md"
echo " 'release-notes.md' generated."

git add CHANGELOG.md
git commit -S -s -m "chore(release): prepare for $VERSION"
git push origin main

git tag -s "$VERSION" -m "Release $VERSION"
git push origin "$VERSION"
echo " tag '$VERSION' pushed upstream."

gh release create "$VERSION" -F "release-notes.md" "$ASSET_PATH"

echo " cleanup..."
rm -f "release-notes.md"

echo "Done!"

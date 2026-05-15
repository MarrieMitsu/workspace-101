#!/usr/bin/env bash
# ==============================================================================
# Script Name: clean.sh
# Description: Cleanup artifacts.
# Author:      MarrieMitsu
# Version:     v0.1.0
# Usage:       ./clean
# ==============================================================================

set -euo pipefail

rm -rf "./www"
rm -rf "./assets/workspace-101.pdf"

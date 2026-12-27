#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Load helpers
# ==========================================

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
source "$MODULE_DIR/lib/github.sh"

# ==========================================
# Repository
# ==========================================

REPO="https://github.com/IdreesInc/Monocraft"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# ==========================================
# Detect latest release
# ==========================================

TAG="$(github_curl -fsSIL \
    -o /dev/null \
    -w '%{url_effective}' \
    "$REPO/releases/latest" |
    sed -E 's#^.*/tag/([^/?]+).*#\1#')"

[[ "$TAG" =~ ^[a-zA-Z0-9._-]+$ ]] || {
    echo "Error: Could not detect Monocraft release."
    exit 1
}

# ==========================================
# Download font
# ==========================================

github_curl -fsSL \
    "$REPO/releases/download/$TAG/Monocraft-ttf.zip" \
    -o "$TMP/font.zip"

# ==========================================
# Extract font
# ==========================================

mkdir "$TMP/extracted"
unzip -q "$TMP/font.zip" -d "$TMP/extracted"

FONT="$(find "$TMP/extracted" -type f \
    -name 'Monocraft.ttf' -print -quit)"

[[ -s "$FONT" ]] || {
    echo "Error: Monocraft.ttf not found."
    exit 1
}

# ==========================================
# Install font
# ==========================================

mkdir -p "$HOME/.termux"

FONT_DEST="$HOME/.termux/font.ttf"
FONT_STAGE=""

cleanup() {
    rm -rf -- "$TMP"

    if [[ -n "$FONT_STAGE" ]]; then
        rm -f -- "$FONT_STAGE"
    fi
}

trap cleanup EXIT

install -m 644 "$FONT" "$FONT_STAGE"
mv -f -- "$FONT_STAGE" "$FONT_DEST"

termux-reload-settings

echo "Monocraft ($TAG) installed successfully!"

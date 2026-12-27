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
FONT_STAGE=""

cleanup() {
    rm -rf -- "$TMP"

    if [[ -n "$FONT_STAGE" ]]; then
        rm -f -- "$FONT_STAGE"
    fi
}

trap cleanup EXIT

# ==========================================
# Detect latest release
# ==========================================

TAG="$(github_curl -fsSIL \
    -o /dev/null \
    -w '%{url_effective}' \
    "$REPO/releases/latest" |
    sed -E 's#^.*/tag/([^/?]+).*#\1#')"

[[ "$TAG" =~ ^[a-zA-Z0-9._-]+$ ]] || {
    echo "Error: Could not detect Monocraft release." >&2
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

mkdir -p "$TMP/extracted"
unzip -q "$TMP/font.zip" -d "$TMP/extracted"

FONT="$(find "$TMP/extracted" -type f \
    -name 'Monocraft.ttf' -print -quit)"

[[ -s "$FONT" ]] || {
    echo "Error: Monocraft.ttf not found." >&2
    exit 1
}

# ==========================================
# Install font
# ==========================================

FONT_DIR="$HOME/.termux"
FONT_DEST="$FONT_DIR/font.ttf"

mkdir -p -- "$FONT_DIR"

if [[ -L "$FONT_DEST" || ( -e "$FONT_DEST" && ! -f "$FONT_DEST" ) ]]; then
    echo "Error: Invalid font destination: $FONT_DEST" >&2
    exit 1
fi

FONT_STAGE="$(mktemp "$FONT_DIR/.font.ttf.XXXXXX")"

install -m 644 -- "$FONT" "$FONT_STAGE"
mv -fT -- "$FONT_STAGE" "$FONT_DEST"

FONT_STAGE=""

termux-reload-settings

echo "Monocraft ($TAG) installed successfully!"

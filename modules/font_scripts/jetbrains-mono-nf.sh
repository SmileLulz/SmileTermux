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

REPO="https://github.com/ryanoasis/nerd-fonts"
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
# Download font
# ==========================================

github_curl -fsSL \
    "$REPO/releases/latest/download/JetBrainsMono.tar.xz" \
    -o "$TMP/font.tar.xz"

# ==========================================
# Extract font
# ==========================================

tar -xJOf "$TMP/font.tar.xz" \
    JetBrainsMonoNerdFont-Regular.ttf \
    > "$TMP/font.ttf"

FONT="$TMP/font.ttf"

[[ -s "$FONT" ]] || {
    echo "Error: Font extraction failed." >&2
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

echo "JetBrainsMono Nerd Font installed successfully!"

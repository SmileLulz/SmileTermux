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
trap 'rm -rf "$TMP"' EXIT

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

[[ -s "$TMP/font.ttf" ]] || {
    echo "Error: Font extraction failed."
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

echo "JetBrainsMono Nerd Font installed successfully!"

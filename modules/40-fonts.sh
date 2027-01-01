#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: MIT
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

REPO_DIR="${DOTFILES_REPO_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
FONT_CONFIG="$REPO_DIR/config/font.txt"
FONT_SCRIPT_DIR="$REPO_DIR/modules/font_scripts"

[[ -f "$FONT_CONFIG" ]] || {
    echo "Error: config/font.txt not found."
    exit 1
}

# Read selection, ignoring blank lines and comments
mapfile -t fonts < <(
    sed -e 's/\r$//' \
        -e 's/^[[:space:]]*//' \
        -e 's/[[:space:]]*$//' \
        -e '/^#/d' \
        -e '/^$/d' \
        "$FONT_CONFIG"
)

[[ ${#fonts[@]} -eq 1 ]] || {
    echo "Error: Select exactly one font in config/font.txt."
    exit 1
}

case "${fonts[0]}" in
    monocraft)
        FONT_SCRIPT="monocraft.sh"
        ;;
    jetbrains-mono-nf)
        FONT_SCRIPT="jetbrains-mono-nf.sh"
        ;;
    fira-code-nf)
        FONT_SCRIPT="fira-code-nf.sh"
        ;;
    *)
        echo "Error: Unknown font: ${fonts[0]}"
        exit 1
        ;;
esac

SCRIPT="$FONT_SCRIPT_DIR/$FONT_SCRIPT"

[[ -f "$SCRIPT" ]] || {
    echo "Error: Font installation script not found: $SCRIPT"
    exit 1
}

bash "$SCRIPT"

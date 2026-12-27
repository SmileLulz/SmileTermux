#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Load helpers
# ==========================================

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

source "$MODULE_DIR/lib/github.sh"

# ==========================================
# Check Fish
# ==========================================

if ! command -v fish >/dev/null 2>&1; then
    echo "Error: Fish is not installed."
    exit 1
fi

# ==========================================
# Plugin configuration
# ==========================================

FISH_CONFIG_DIR="$HOME/.config/fish"
PLUGIN_LIST="$FISH_CONFIG_DIR/fish_plugins"

[[ -s "$PLUGIN_LIST" ]] || {
    echo "Error: Fish plugin manifest not found."
    exit 1
}

# ==========================================
# Temporary directory
# ==========================================

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

SHIM_DIR="$TMP_DIR/shim"
REAL_CURL="$(type -P curl)"

[[ -x "$REAL_CURL" ]] || {
    echo "Error: System curl executable not found." >&2
    exit 1
}

mkdir -p "$SHIM_DIR"

cp "$MODULE_DIR/lib/curl-shim" "$SHIM_DIR/curl"
chmod 700 "$SHIM_DIR/curl"

# ==========================================
# Fish execution with curl shim
# ==========================================

run_fish() {
    GITHUB_HELPER="$MODULE_DIR/lib/github.sh" \
    GITHUB_REAL_CURL="$REAL_CURL" \
    GITHUB_CURL_SHIM_DIR="$SHIM_DIR" \
        fish "$@"
}

# ==========================================
# Bootstrap Fisher
# ==========================================

if fish -c 'type -q fisher'; then
    echo "Fisher is already installed."
else
    echo "Downloading Fisher..."

    github_curl -fsSL \
        "https://github.com/jorgebucaran/fisher/raw/refs/heads/main/functions/fisher.fish" \
        -o "$TMP_DIR/fisher.fish"
fi

# ==========================================
# Synchronize plugins
# ==========================================

echo "Synchronizing Fish plugins..."

if [[ -s "$TMP_DIR/fisher.fish" ]]; then
    run_fish -c '
        set -gx PATH "$GITHUB_CURL_SHIM_DIR" $PATH
        source "$argv[1]"
        and fisher update
    ' "$TMP_DIR/fisher.fish"
else
    run_fish -c '
        set -gx PATH "$GITHUB_CURL_SHIM_DIR" $PATH
        fisher update
    '
fi

echo "Fish plugins synchronized successfully!"

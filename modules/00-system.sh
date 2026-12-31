#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Repository configuration
# ==========================================

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="${DOTFILES_REPO_DIR:-$(cd -- "$MODULE_DIR/.." && pwd -P)}"
SHELL_CONFIG="$REPO_DIR/config/shell.txt"

# ==========================================
# Termux verification
# ==========================================

if ! command -v pkg >/dev/null 2>&1; then
    echo "Error: This installer must run inside Termux." >&2
    exit 1
fi

# ==========================================
# Validate shell configuration
# ==========================================

[[ -f "$SHELL_CONFIG" ]] || {
    echo "Error: config/shell.txt not found." >&2
    exit 1
}

mapfile -t shells < <(
    sed \
        -e 's/\r$//' \
        -e 's/[[:space:]]*#.*$//' \
        -e 's/^[[:space:]]*//' \
        -e 's/[[:space:]]*$//' \
        -e '/^$/d' \
        "$SHELL_CONFIG"
)

if (( ${#shells[@]} != 1 )); then
    echo "Error: Select exactly one shell in config/shell.txt." >&2
    exit 1
fi

SELECTED_SHELL="${shells[0]}"

case "$SELECTED_SHELL" in
    bash|fish|zsh)
        ;;
    *)
        echo "Error: Unsupported shell: $SELECTED_SHELL" >&2
        echo "Available shells: bash, fish, zsh" >&2
        exit 1
        ;;
esac

echo "Selected shell: $SELECTED_SHELL"
echo "Shell configuration validated."

# ==========================================
# APT configuration
# ==========================================

echo "Configuring APT defaults..."

APT_CONFIG_DIR="$PREFIX/etc/apt/apt.conf.d"

mkdir -p "$APT_CONFIG_DIR"

cat > "$APT_CONFIG_DIR/99no-recommends" <<'EOF'
APT::Install-Recommends "false";
EOF

echo "APT recommendations disabled by default!"

# ==========================================
# APT UI configuration
# ==========================================

APT_UI_SOURCE="$REPO_DIR/config/apt/99smile-termux-ui.conf"
APT_UI_DIR="$PREFIX/etc/apt/apt.conf.d"
APT_UI_DEST="$APT_UI_DIR/99smile-termux-ui.conf"

[[ -f "$APT_UI_SOURCE" && ! -L "$APT_UI_SOURCE" ]] || {
    echo "Error: APT UI configuration not found." >&2
    exit 1
}

mkdir -p "$APT_UI_DIR"

if [[ -L "$APT_UI_DEST" ]]; then
    echo "Error: APT UI configuration destination is a symlink." >&2
    exit 1
elif [[ -e "$APT_UI_DEST" && ! -f "$APT_UI_DEST" ]]; then
    echo "Error: Invalid APT UI configuration destination." >&2
    exit 1
elif [[ -f "$APT_UI_DEST" ]] && cmp -s "$APT_UI_SOURCE" "$APT_UI_DEST"; then
    echo "APT UI configuration is already up to date."
else
    if [[ -e "$APT_UI_DEST" ]]; then
        printf 'Replace existing APT UI configuration? [y/N] ' > /dev/tty

        answer=""
        if [[ -r /dev/tty ]]; then
            IFS= read -r answer < /dev/tty || true
        fi

        if [[ ! "$answer" =~ ^[Yy]$ ]]; then
            echo "Keeping existing APT UI configuration."
        else
            install -m 644 "$APT_UI_SOURCE" "$APT_UI_DEST"
            echo "APT UI configuration updated."
        fi
    else
        install -m 644 "$APT_UI_SOURCE" "$APT_UI_DEST"
        echo "APT UI configuration installed."
    fi
fi

# ==========================================
# Setup package mirrors
# ==========================================

echo
echo "Configuring package mirrors..."
termux-change-repo

# ==========================================
# System update
# ==========================================

echo
echo "Updating package repositories..."
pkg update

echo
echo "Upgrading installed packages..."
pkg upgrade -y

# ==========================================
# Install selected shell
# ==========================================

echo
echo "Installing selected shell: $SELECTED_SHELL"
pkg install -y --no-install-recommends "$SELECTED_SHELL"

command -v "$SELECTED_SHELL" >/dev/null 2>&1 || {
    echo "Error: Shell installation failed: $SELECTED_SHELL" >&2
    exit 1
}

# ==========================================
# Set default shell
# ==========================================

echo
echo "Setting default shell..."

chsh -s "$SELECTED_SHELL"

echo "Default shell set to $SELECTED_SHELL."

# ==========================================
# Remote access authentication
# ==========================================

if ! command -v passwd >/dev/null 2>&1; then
    echo "Installing Termux password authentication utility..."
    pkg install -y termux-auth
fi

if ! command -v passwd >/dev/null 2>&1; then
    echo "Error: passwd command is unavailable." >&2
    exit 1
fi

echo
echo "Set a password (for any remote access authentication):"
passwd

# ==========================================
# Storage setup
# ==========================================

echo
echo "Setting up storage permission..."
termux-setup-storage

echo "Storage permission setup completed!"

# ==========================================
# Local directories setup
# ==========================================

echo
echo "Creating local directories..."

mkdir -p \
    "$HOME/.local/bin" \
    "$HOME/.local/lib"

echo "Local binary directory created!"

# ==========================================
# Completion
# ==========================================

echo
echo "System setup completed!"

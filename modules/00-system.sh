#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: MIT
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

if [[ -z "${PREFIX:-}" || ! -r "$PREFIX/bin/termux-setup-package-manager" ]]; then
    echo "Error: Invalid Termux environment." >&2
    exit 1
fi

# ==========================================
# Package manager verification
# ==========================================

source "$PREFIX/bin/termux-setup-package-manager"

if [[ "${TERMUX_APP_PACKAGE_MANAGER:-}" != "pacman" ]]; then
    echo "Error: SmileTermux requires the Pacman bootstrap." >&2
    echo "Detected package manager: ${TERMUX_APP_PACKAGE_MANAGER:-unknown}" >&2
    echo >&2
    echo "Switch to the Pacman bootstrap before running this installer." >&2
    echo "See: https://termux-pacman.dev/" >&2
    exit 1
fi

command -v pacman >/dev/null 2>&1 || {
    echo "Error: pacman command is unavailable." >&2
    exit 1
}

[[ -s "$PREFIX/etc/pacman.conf" ]] || {
    echo "Error: Pacman configuration is missing." >&2
    exit 1
}

echo "Package manager: Pacman"
echo "Pacman environment verified!"

# ==========================================
# Pacman preferences
# ==========================================

PACMAN_CONF="$PREFIX/etc/pacman.conf"

[[ -f "$PACMAN_CONF" && ! -L "$PACMAN_CONF" ]] || {
    echo "Error: Invalid Pacman configuration." >&2
    exit 1
}

PACMAN_CONF_TMP="$(mktemp "$PREFIX/etc/.pacman.conf.XXXXXX")"

if ! awk '
BEGIN {
    in_options = 0
    found_options = 0
}

/^[[:space:]]*\[/ {
    if ($0 ~ /^[[:space:]]*\[options\][[:space:]]*$/) {
        in_options = 1
        found_options = 1

        print
        print "Color"
        print "CheckSpace"
        print "ParallelDownloads = 5"
        next
    }

    in_options = 0
}

{
    if (in_options) {
        line = $0
        sub(/^[[:space:]]*/, "", line)

        if (line ~ /^Color([[:space:]]*(#.*)?)?$/)
            next

        if (line ~ /^CheckSpace([[:space:]]*(#.*)?)?$/)
            next

        if (line ~ /^ParallelDownloads[[:space:]]*=/)
            next

        if (line ~ /^VerbosePkgLists([[:space:]]*(#.*)?)?$/)
            next
    }

    print
}

END {
    if (!found_options)
        exit 1
}
' "$PACMAN_CONF" > "$PACMAN_CONF_TMP"; then
    rm -f -- "$PACMAN_CONF_TMP"
    echo "Error: Could not update Pacman configuration." >&2
    exit 1
fi

chmod --reference="$PACMAN_CONF" "$PACMAN_CONF_TMP"

if ! mv -f -- "$PACMAN_CONF_TMP" "$PACMAN_CONF"; then
    rm -f -- "$PACMAN_CONF_TMP"
    echo "Error: Could not replace Pacman configuration." >&2
    exit 1
fi

echo "Pacman preferences configured!"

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
echo "Shell configuration validated!"

# ==========================================
# System update
# ==========================================

echo
echo "Updating system and package repositories..."

pacman -Syyu --noconfirm

# ==========================================
# Install selected shell
# ==========================================

echo
echo "Installing selected shell: $SELECTED_SHELL"

pacman -S --needed --noconfirm "$SELECTED_SHELL"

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

echo "Default shell set to $SELECTED_SHELL!"

# ==========================================
# Remote access authentication
# ==========================================

if ! command -v passwd >/dev/null 2>&1; then
    echo
    echo "Installing Termux password authentication utility..."

    pacman -S --needed --noconfirm termux-auth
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

echo "Local directories created!"

# ==========================================
# Completion
# ==========================================

echo
echo "System setup completed!"

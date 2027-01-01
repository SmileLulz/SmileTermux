#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: MIT
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Repository configuration
# ==========================================

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="${DOTFILES_REPO_DIR:-$(cd -- "$MODULE_DIR/.." && pwd -P)}"

PACKAGES_FILE="$REPO_DIR/config/packages.txt"

# ==========================================
# Package manager verification
# ==========================================

[[ -r "${PREFIX:-}/bin/termux-setup-package-manager" ]] || {
    echo "Error: Termux package manager configuration not found." >&2
    exit 1
}

source "$PREFIX/bin/termux-setup-package-manager"

if [[ "${TERMUX_APP_PACKAGE_MANAGER:-}" != "pacman" ]]; then
    echo "Error: This module requires the Pacman bootstrap." >&2
    exit 1
fi

command -v pacman >/dev/null 2>&1 || {
    echo "Error: pacman command is unavailable." >&2
    exit 1
}

# ==========================================
# Package configuration
# ==========================================

[[ -f "$PACKAGES_FILE" ]] || {
    echo "Error: config/packages.txt not found." >&2
    exit 1
}

mapfile -t packages < <(
    sed \
        -e 's/\r$//' \
        -e 's/[[:space:]]*#.*$//' \
        -e 's/^[[:space:]]*//' \
        -e 's/[[:space:]]*$//' \
        -e '/^$/d' \
        "$PACKAGES_FILE"
)

if (( ${#packages[@]} == 0 )); then
    echo "No packages to install. Skipping."
    exit 0
fi

# ==========================================
# Validate package names
# ==========================================

for package in "${packages[@]}"; do
    [[ "$package" =~ ^[a-zA-Z0-9@._+-]+$ ]] || {
        echo "Error: Invalid package name: $package" >&2
        exit 1
    }
done

# ==========================================
# Install packages
# ==========================================

echo "Updating system and installing ${#packages[@]} configured packages..."

pacman -Syu --needed --noconfirm "${packages[@]}"

echo "Package installation completed!"

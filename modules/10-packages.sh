#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

PACKAGES_FILE="$DOTFILES_REPO_DIR/config/packages.txt"

if [[ ! -f "$PACKAGES_FILE" ]]; then
    echo "Error: config/packages.txt not found."
    exit 1
fi

# Read packages, ignoring blank lines and comments.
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

echo "Installing ${#packages[@]} packages..."

pkg install -y --no-install-recommends "${packages[@]}"

echo "Package installation completed!"

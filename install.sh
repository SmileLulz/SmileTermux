#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: MIT
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Directories
# ==========================================

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
MODULE_DIR="$REPO_DIR/modules"

export DOTFILES_REPO_DIR="$REPO_DIR"

# ==========================================
# Module execution
# ==========================================

run_module() {
    local module="$1"
    local module_path="$MODULE_DIR/$module"

    [[ -f "$module_path" ]] || {
        echo "Error: Missing module: $module_path" >&2
        exit 1
    }

    echo
    echo "========================================"
    echo "Running: $module"
    echo "========================================"

    bash "$module_path"
}

# ==========================================
# Usage
# ==========================================

usage() {
    cat <<'EOF'
Termux Setup

Usage:
    bash install.sh [module]

Modules:
    all               Run all modules (default)
    system            System update and configuration
    packages          Install configured packages
    dotfiles          Deploy home configurations
    fish-plugins      Install/update Fisher and configured Fish plugins
    external-assets   Install external assets
    font              Install configured font
    theme             Apply configured theme
    binaries          Install custom binaries

Options:
    -h, --help        Display this help message

Examples:
    bash install.sh
    bash install.sh all
    bash install.sh font
    bash install.sh packages
    bash install.sh binaries
EOF
}

# ==========================================
# Argument handling
# ==========================================

if (( $# > 1 )); then
    echo "Error: Expected at most one argument." >&2
    usage
    exit 1
fi

ACTION="${1:-all}"

case "$ACTION" in
    all)
        MODULES=(
            "00-system.sh"
            "10-packages.sh"
            "20-dotfiles.sh"
            "21-fish-plugins.sh"
            "30-external-assets.sh"
            "40-fonts.sh"
            "41-theme.sh"
            "50-binaries.sh"
        )
        ;;

    system)
        MODULES=("00-system.sh")
        ;;

    packages)
        MODULES=("10-packages.sh")
        ;;

    dotfiles)
        MODULES=("20-dotfiles.sh")
        ;;

    fish-plugins)
        MODULES=("21-fish-plugins.sh")
        ;;

    external-assets)
        MODULES=("30-external-assets.sh")
        ;;

    font)
        MODULES=("40-fonts.sh")
        ;;

    theme)
        MODULES=("41-theme.sh")
        ;;

    binaries)
        MODULES=("50-binaries.sh")
        ;;

    -h|--help|help)
        usage
        exit 0
        ;;

    *)
        echo "Error: Unknown module '$ACTION'." >&2
        echo
        usage
        exit 1
        ;;
esac

# ==========================================
# Termux / Pacman verification
# ==========================================

[[ -n "${PREFIX:-}" && -r "$PREFIX/bin/termux-setup-package-manager" ]] || {
    echo "Error: Invalid Termux environment." >&2
    exit 1
}

if ! source "$PREFIX/bin/termux-setup-package-manager"; then
    echo "Error: Could not detect the active package manager." >&2
    exit 1
fi

if [[ "${TERMUX_APP_PACKAGE_MANAGER:-}" != "pacman" ]]; then
    echo "Error: SmileTermux requires the Pacman bootstrap." >&2
    echo "Run switch-to-pacman.sh before installing SmileTermux." >&2
    exit 1
fi

command -v pacman >/dev/null 2>&1 || {
    echo "Error: Pacman executable is unavailable." >&2
    exit 1
}

# ==========================================
# Execute
# ==========================================

for module in "${MODULES[@]}"; do
    run_module "$module"
done

echo
echo "Termux setup completed successfully!"

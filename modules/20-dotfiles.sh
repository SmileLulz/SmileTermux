#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Directories
# ==========================================

MODULE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_DIR="${DOTFILES_REPO_DIR:-$(cd -- "$MODULE_DIR/.." && pwd -P)}"
SOURCE_DIR="$REPO_DIR/home"

# ==========================================
# Requirements
# ==========================================

[[ -d "$SOURCE_DIR" && ! -L "$SOURCE_DIR" ]] || {
    echo "Error: Repository home directory not found." >&2
    exit 1
}

[[ -d "$HOME" ]] || {
    echo "Error: Home directory not found." >&2
    exit 1
}

for cmd in cp cmp ln mkdir mktemp mv readlink; do
    command -v "$cmd" >/dev/null 2>&1 || {
        echo "Error: Required command not found: $cmd" >&2
        exit 1
    }
done

# ==========================================
# Counters
# ==========================================

COPIED=0
SKIPPED=0
UNCHANGED=0
ERRORS=0

# ==========================================
# Helpers
# ==========================================

report_error() {
    echo "Error: $*" >&2
    ERRORS=$((ERRORS + 1))
}

confirm_overwrite() {
    local rel="$1"
    local answer

    if [[ ! -r /dev/tty || ! -w /dev/tty ]]; then
        echo "Skipping existing file (no interactive terminal): $rel"
        return 1
    fi

    printf 'Overwrite %s? [y/N] ' "$rel" > /dev/tty

    if ! IFS= read -r answer < /dev/tty; then
        echo "Skipping: $rel"
        return 1
    fi

    [[ "$answer" =~ ^[Yy]$ ]]
}

# ==========================================
# Destination safety
# ==========================================

check_destination_parent() {
    local relative_parent="$1"
    local current="$HOME"
    local component
    local -a components=()

    [[ -z "$relative_parent" || "$relative_parent" == "." ]] && return 0

    IFS='/' read -r -a components <<< "$relative_parent"

    for component in "${components[@]}"; do
        current="$current/$component"

        if [[ -L "$current" ]]; then
            report_error "Refusing symlinked destination directory: $current"
            return 1
        fi

        if [[ -e "$current" && ! -d "$current" ]]; then
            report_error "Destination parent is not a directory: $current"
            return 1
        fi
    done
}

# ==========================================
# Deploy individual entries
# ==========================================

deploy_entry() {
    local src="$1"
    local dst="$2"
    local rel="$3"

    local parent base stage target child
    local child_name child_rel child_dst

    # --------------------------------------
    # Directories: merge, never delete extras
    # --------------------------------------

    if [[ -d "$src" && ! -L "$src" ]]; then

        if [[ -L "$dst" || ( -e "$dst" && ! -d "$dst" ) ]]; then
            report_error "Cannot deploy directory over a file or symlink: $rel"
            return 0
        fi

        parent="${rel%/*}"
        [[ "$parent" == "$rel" ]] && parent=""

        if ! check_destination_parent "$parent"; then
            return 0
        fi

        if [[ ! -d "$dst" ]]; then
            if ! mkdir -p -- "$dst"; then
                report_error "Could not create directory: $dst"
                return 0
            fi
        fi

        # Include hidden files and directories.
        shopt -s dotglob nullglob

        for child in "$src"/*; do
            [[ -e "$child" || -L "$child" ]] || continue

            child_name="${child##*/}"
            child_rel="$rel/$child_name"
            child_dst="$dst/$child_name"

            deploy_entry "$child" "$child_dst" "$child_rel"
        done

        return 0
    fi

    # --------------------------------------
    # Regular files and symlinks only
    # --------------------------------------

    if [[ ! -f "$src" && ! -L "$src" ]]; then
        report_error "Unsupported source type: $src"
        return 0
    fi

    parent="${rel%/*}"
    [[ "$parent" == "$rel" ]] && parent=""

    if ! check_destination_parent "$parent"; then
        return 0
    fi

    # Never replace a real directory with a file or symlink.
    if [[ -d "$dst" && ! -L "$dst" ]]; then
        report_error "Destination is a directory: $rel"
        return 0
    fi

    # --------------------------------------
    # Detect identical files
    # --------------------------------------

    if [[ -f "$src" && ! -L "$src" &&
          -f "$dst" && ! -L "$dst" ]]; then

        if cmp -s -- "$src" "$dst"; then
            echo "Unchanged: $rel"
            UNCHANGED=$((UNCHANGED + 1))
            return 0
        fi
    fi

    if [[ -L "$src" && -L "$dst" ]]; then
        if [[ "$(readlink -- "$src")" == "$(readlink -- "$dst")" ]]; then
            echo "Unchanged: $rel"
            UNCHANGED=$((UNCHANGED + 1))
            return 0
        fi
    fi

    # --------------------------------------
    # Ask before overwriting
    # --------------------------------------

    if [[ -e "$dst" || -L "$dst" ]]; then
        if ! confirm_overwrite "$rel"; then
            SKIPPED=$((SKIPPED + 1))
            return 0
        fi
    fi

    # --------------------------------------
    # Stage replacement
    # --------------------------------------

    local dst_dir="${dst%/*}"
    base="${dst##*/}"

    if ! mkdir -p -- "$dst_dir"; then
        report_error "Could not create destination directory: $dst_dir"
        return 0
    fi

    stage="$(mktemp "$dst_dir/.${base}.XXXXXX")" || {
        report_error "Could not create temporary file: $rel"
        return 0
    }

    if [[ -L "$src" ]]; then
        target="$(readlink -- "$src")"

        rm -f -- "$stage"

        if ! ln -s -- "$target" "$stage"; then
            rm -f -- "$stage"
            report_error "Could not stage symlink: $rel"
            return 0
        fi
    else
        if ! cp -p -- "$src" "$stage"; then
            rm -f -- "$stage"
            report_error "Could not copy file: $rel"
            return 0
        fi
    fi

    # -T prevents following a destination symlink to a directory.
    if ! mv -fT -- "$stage" "$dst"; then
        rm -f -- "$stage"
        report_error "Could not install: $rel"
        return 0
    fi

    echo "Installed: $rel"
    COPIED=$((COPIED + 1))
}

# ==========================================
# Deployment
# ==========================================

echo "Deploying configuration files..."
echo "Existing files require individual confirmation."
echo "Unrelated destination files will be preserved."
echo

shopt -s dotglob nullglob

for entry in "$SOURCE_DIR"/*; do
    [[ -e "$entry" || -L "$entry" ]] || continue

    name="${entry##*/}"

    deploy_entry "$entry" "$HOME/$name" "$name"
done

# ==========================================
# Summary
# ==========================================

echo
echo "=========================================="
echo "Configuration deployment summary"
echo "=========================================="
echo "Installed:  $COPIED"
echo "Unchanged:  $UNCHANGED"
echo "Skipped:    $SKIPPED"
echo "Errors:     $ERRORS"

echo

if (( ERRORS > 0 )); then
    echo "Configuration deployment completed with errors." >&2
    exit 1
fi

echo "Configuration deployment completed successfully!"

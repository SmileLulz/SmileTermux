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
# Temporary directory
# ==========================================

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# ==========================================
# GitHub binary installer
# ==========================================

install_github_binary() {
    local repo="$1"
    local asset_regex="$2"
    local binary_name="$3"

    local release_url release_tag asset_path filename
    local -a matches=()

    # --------------------------------------
    # Detect latest release
    # --------------------------------------

    release_url="$(github_curl -fsSL \
        -o /dev/null \
        -w '%{url_effective}' \
        "https://github.com/$repo/releases/latest")"

    release_tag="$(sed -nE \
        's#^.*/releases/tag/([^/?]+).*#\1#p' \
        <<< "$release_url")"

    [[ -n "$release_tag" ]] || {
        echo "Error: Could not detect latest release of $repo."
        return 1
    }

    # --------------------------------------
    # Fetch release assets
    # --------------------------------------

    github_curl -fsSL \
        "https://github.com/$repo/releases/expanded_assets/$release_tag" \
        -o "$TMP_DIR/release.html"

    # --------------------------------------
    # Find matching asset
    # --------------------------------------

    mapfile -t matches < <(
        grep -oE "href=\"/${repo}/releases/download/[^\" ]+\"" \
            "$TMP_DIR/release.html" |
        sed -E 's/^href="//; s/"$//' |
        while IFS= read -r path; do
            filename="${path##*/}"

            [[ "$filename" =~ $asset_regex ]] &&
                printf '%s\n' "$path"
        done
    )

    if (( ${#matches[@]} != 1 )); then
        echo "Error: Expected one matching asset, found ${#matches[@]}."
        echo "Repository: $repo"
        echo "Regex: $asset_regex"
        return 1
    fi

    asset_path="${matches[0]}"

    # --------------------------------------
    # Download binary
    # --------------------------------------

    echo "Installing $binary_name ($release_tag)..."

    github_curl -fsSL \
        "https://github.com${asset_path}" \
        -o "$TMP_DIR/$binary_name"

    [[ -s "$TMP_DIR/$binary_name" ]] || {
        echo "Error: Downloaded binary is empty."
        return 1
    }

    # --------------------------------------
    # Install binary
    # --------------------------------------

    DEST_DIR="$HOME/.local/bin"
    DEST="$DEST_DIR/$binary_name"

    [[ "$binary_name" =~ ^[a-zA-Z0-9._-]+$ ]] || {
        echo "Error: Invalid binary name: $binary_name" >&2
        return 1
    }

    mkdir -p "$DEST_DIR"

    [[ ! -d "$DEST" ]] || {
        echo "Error: Binary destination is a directory: $DEST" >&2
        return 1
    }

    STAGED="$(mktemp "$DEST_DIR/.${binary_name}.XXXXXX")"

    if ! install -m755 "$TMP_DIR/$binary_name" "$STAGED"; then
        rm -f -- "$STAGED"
        return 1
    fi

    if ! mv -f -- "$STAGED" "$DEST"; then
        rm -f -- "$STAGED"
        return 1
    fi

    echo "$binary_name installed successfully!"
}

# ==========================================
# Binary list
# ==========================================

install_github_binary \
    "SmileLulz/pkgferry" \
    '^pkgferry-android-arm64$' \
    "pkgferry"

install_github_binary \
    "SmileLulz/runstash" \
    '^runstash-[0-9]+\.[0-9]+\.[0-9]+-android-arm64$' \
    "runstash"

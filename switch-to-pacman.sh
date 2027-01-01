#!/data/data/com.termux/files/usr/bin/bash

# SPDX-License-Identifier: MIT
# Copyright (C) 2026 SmileLulz

set -Eeuo pipefail

# ==========================================
# Repository
# ==========================================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

GITHUB_HELPER="$SCRIPT_DIR/modules/lib/github.sh"

[[ -f "$GITHUB_HELPER" ]] || {
    echo "Error: GitHub helper not found." >&2
    exit 1
}

source "$GITHUB_HELPER"

GITHUB_REAL_CURL="$(type -P curl || true)"

[[ -n "$GITHUB_REAL_CURL" && -x "$GITHUB_REAL_CURL" ]] || {
    echo "Error: curl executable not found." >&2
    exit 1
}

export GITHUB_REAL_CURL

# ==========================================
# Termux verification
# ==========================================

[[ -n "${PREFIX:-}" && -d "$PREFIX" ]] || {
    echo "Error: This script must run inside Termux." >&2
    exit 1
}

[[ "$PREFIX" == */usr ]] || {
    echo "Error: Unexpected Termux prefix: $PREFIX" >&2
    exit 1
}

PACKAGE_MANAGER_SCRIPT="$PREFIX/bin/termux-setup-package-manager"

[[ -r "$PACKAGE_MANAGER_SCRIPT" ]] || {
    echo "Error: Cannot detect the active package manager." >&2
    exit 1
}

source "$PACKAGE_MANAGER_SCRIPT"

case "${TERMUX_APP_PACKAGE_MANAGER:-}" in
    apt)
        ;;
    pacman)
        echo "Pacman is already active. Nothing to migrate."
        exit 0
        ;;
    *)
        echo "Error: Unsupported or unknown package manager." >&2
        exit 1
        ;;
esac

echo "Current package manager: APT"

# ==========================================
# Architecture
# ==========================================

case "$(uname -m)" in
    aarch64|arm64)
        ARCH="aarch64"
        ;;
    arm|armv7l|armv8l)
        ARCH="arm"
        ;;
    i686|i386)
        ARCH="i686"
        ;;
    x86_64|amd64)
        ARCH="x86_64"
        ;;
    *)
        echo "Error: Unsupported architecture: $(uname -m)" >&2
        exit 1
        ;;
esac

ASSET_NAME="bootstrap-${ARCH}.zip"

echo "Device architecture: $ARCH"

# ==========================================
# Requirements
# ==========================================

for cmd in jq unzip sha256sum awk df; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: Required command not found: $cmd" >&2
        echo "Install it using: pkg install $cmd" >&2
        exit 1
    fi
done

declare -F github_curl >/dev/null || {
    echo "Error: github_curl helper is unavailable." >&2
    exit 1
}

# ==========================================
# Paths
# ==========================================

TERMUX_FILES_ROOT="${PREFIX%/usr}"
STAGED_PREFIX="$TERMUX_FILES_ROOT/usr-n"

STATE_DIR="$HOME/.cache/smiletermux-pacman"
FINALIZER="$STATE_DIR/finalize.sh"

mkdir -p -- "$STATE_DIR"

[[ ! -e "$STAGED_PREFIX" && ! -L "$STAGED_PREFIX" ]] || {
    echo "Error: Staging directory already exists:" >&2
    echo "$STAGED_PREFIX" >&2
    echo "Inspect or remove it before retrying." >&2
    exit 1
}

# ==========================================
# Temporary workspace
# ==========================================

TMP_DIR="$(mktemp -d "$STATE_DIR/.work.XXXXXX")"

ARCHIVE="$TMP_DIR/$ASSET_NAME"
RELEASE_JSON="$TMP_DIR/release.json"

STAGE_CREATED=0
KEEP_STAGE=0

cleanup() {
    rm -rf -- "$TMP_DIR"

    if (( STAGE_CREATED == 1 && KEEP_STAGE == 0 )); then
        rm -rf -- "$STAGED_PREFIX"
    fi
}

trap cleanup EXIT

# ==========================================
# Fetch latest release metadata
# ==========================================

API_URL="https://api.github.com/repos/termux-pacman/termux-packages/releases/latest"

echo
echo "Checking latest Pacman bootstrap release..."

github_curl_multi -fsSL \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "$API_URL" \
    -o "$RELEASE_JSON"

RELEASE_TAG="$(jq -er '.tag_name' "$RELEASE_JSON")"

# ==========================================
# Find matching bootstrap asset
# ==========================================

mapfile -t ASSET_INFO < <(
    jq -er --arg name "$ASSET_NAME" '
        [.assets[] | select(.name == $name)] as $assets
        | if ($assets | length) != 1 then
            error("Expected exactly one bootstrap asset")
          elif (($assets[0].digest // "")
                | test("^sha256:[0-9a-fA-F]{64}$") | not) then
            error("Missing SHA-256 release digest")
          else
            [
                $assets[0].browser_download_url,
                $assets[0].digest
            ]
            | .[]
          end
    ' "$RELEASE_JSON"
)

if (( ${#ASSET_INFO[@]} != 2 )); then
    echo "Error: Could not identify bootstrap asset and checksum." >&2
    exit 1
fi

ASSET_URL="${ASSET_INFO[0]}"
EXPECTED_DIGEST="${ASSET_INFO[1]#sha256:}"

case "$ASSET_URL" in
    https://github.com/termux-pacman/termux-packages/releases/download/*/"$ASSET_NAME")
        ;;
    *)
        echo "Error: Unexpected bootstrap download URL." >&2
        exit 1
        ;;
esac

echo "Latest release: $RELEASE_TAG"
echo "Bootstrap asset: $ASSET_NAME"

# ==========================================
# Download bootstrap
# ==========================================

echo
echo "Downloading Pacman bootstrap..."

github_curl -fsSL \
    "$ASSET_URL" \
    -o "$ARCHIVE"

# ==========================================
# Verify checksum
# ==========================================

echo
echo "Verifying bootstrap SHA-256..."

ACTUAL_DIGEST="$(sha256sum -- "$ARCHIVE" | awk '{print $1}')"

if [[ "${ACTUAL_DIGEST,,}" != "${EXPECTED_DIGEST,,}" ]]; then
    echo "Error: Bootstrap checksum mismatch." >&2
    echo "Expected: $EXPECTED_DIGEST" >&2
    echo "Received: $ACTUAL_DIGEST" >&2
    exit 1
fi

echo "SHA-256 verification successful."

# ==========================================
# Verify archive
# ==========================================

unzip -tq "$ARCHIVE" >/dev/null || {
    echo "Error: Bootstrap archive is corrupted." >&2
    exit 1
}

# Reject archive paths that escape the staging directory.
while IFS= read -r entry; do
    entry="${entry#./}"

    case "$entry" in
        /*|..|../*|*/../*|*/..)
            echo "Error: Unsafe archive path: $entry" >&2
            exit 1
            ;;
    esac
done < <(unzip -Z1 "$ARCHIVE")

# ==========================================
# Extract bootstrap
# ==========================================

echo
echo "Extracting Pacman bootstrap..."

mkdir -m 700 -- "$STAGED_PREFIX"
STAGE_CREATED=1

unzip -q "$ARCHIVE" -d "$STAGED_PREFIX"

SYMLINKS_FILE="$STAGED_PREFIX/SYMLINKS.txt"

[[ -f "$SYMLINKS_FILE" ]] || {
    echo "Error: Bootstrap SYMLINKS.txt not found." >&2
    exit 1
}

# ==========================================
# Restore symbolic links
# ==========================================

echo "Restoring bootstrap symbolic links..."

while IFS= read -r entry || [[ -n "$entry" ]]; do
    entry="${entry%$'\r'}"

    [[ -z "$entry" ]] && continue

    [[ "$entry" == *"←"* ]] || {
        echo "Error: Invalid symlink entry: $entry" >&2
        exit 1
    }

    target="${entry%%←*}"
    link="${entry#*←}"

    [[ "$link" != *"←"* ]] || {
        echo "Error: Invalid symlink entry: $entry" >&2
        exit 1
    }

    [[ -n "$target" && -n "$link" ]] || {
        echo "Error: Empty symlink target or path." >&2
        exit 1
    }

    while [[ "$link" == ./* ]]; do
        link="${link#./}"
    done

    case "$link" in
        /*|..|../*|*/../*|*/..)
            echo "Error: Unsafe symlink path: $link" >&2
            exit 1
            ;;
    esac

    LINK_PATH="$STAGED_PREFIX/$link"

    [[ ! -e "$LINK_PATH" && ! -L "$LINK_PATH" ]] || {
        echo "Error: Symlink destination already exists: $link" >&2
        exit 1
    }

    mkdir -p -- "$(dirname -- "$LINK_PATH")"

    ln -s -- "$target" "$LINK_PATH"

done < "$SYMLINKS_FILE"

rm -f -- "$SYMLINKS_FILE"

# ==========================================
# Executable permissions
# ==========================================

echo "Setting executable permissions..."

for directory in bin libexec; do
    if [[ -d "$STAGED_PREFIX/$directory" ]]; then
        chmod -R 700 -- "$STAGED_PREFIX/$directory"
    fi
done

# ==========================================
# Validate extracted bootstrap
# ==========================================

[[ -x "$STAGED_PREFIX/bin/pacman" ]] || {
    echo "Error: Pacman executable is missing." >&2
    exit 1
}

[[ -x "$STAGED_PREFIX/bin/login" ]] || {
    echo "Error: Termux login executable is missing." >&2
    exit 1
}

[[ -f "$STAGED_PREFIX/etc/pacman.conf" ]] || {
    echo "Error: Pacman configuration is missing." >&2
    exit 1
}

[[ -f "$STAGED_PREFIX/bin/termux-setup-package-manager" ]] || {
    echo "Error: Package manager configuration is missing." >&2
    exit 1
}

# ==========================================
# Generate finalizer
# ==========================================

{
    printf '%s\n' \
        '#!/system/bin/sh' \
        'set -eu'

    printf "FILES_ROOT='%s'\n" "$TERMUX_FILES_ROOT"

    cat <<'FINALIZER_BODY'

PREFIX="$FILES_ROOT/usr"
STAGED_PREFIX="$FILES_ROOT/usr-n"
TOYBOX="/system/bin/toybox"

# ==========================================
# Environment verification
# ==========================================

if [ ! -x "$TOYBOX" ]; then
    echo "Error: Android Toybox is unavailable."
    exit 1
fi

if [ ! -d "$FILES_ROOT" ]; then
    echo "Error: Termux files directory not found."
    exit 1
fi

if [ "$PREFIX" != "$FILES_ROOT/usr" ] ||
   [ "$STAGED_PREFIX" != "$FILES_ROOT/usr-n" ]; then
    echo "Error: Unexpected migration paths."
    exit 1
fi

if [ ! -d "$PREFIX" ] || [ -L "$PREFIX" ]; then
    echo "Error: Existing Termux prefix is invalid."
    exit 1
fi

if [ ! -d "$STAGED_PREFIX" ] || [ -L "$STAGED_PREFIX" ]; then
    echo "Error: Staged Pacman bootstrap is missing."
    exit 1
fi

if [ ! -x "$STAGED_PREFIX/bin/pacman" ] ||
   [ ! -f "$STAGED_PREFIX/etc/pacman.conf" ]; then
    echo "Error: Staged bootstrap validation failed."
    exit 1
fi

# ==========================================
# Final confirmation
# ==========================================

echo
echo "=========================================="
echo "       SMILETERMUX PACMAN MIGRATION"
echo "=========================================="
echo
echo "This will replace:"
echo "$PREFIX"
echo
echo "With the staged Pacman bootstrap:"
echo "$STAGED_PREFIX"
echo
echo "Installed APT packages and old system"
echo "configuration will be removed."
echo
echo "Your Termux home directory is preserved."
echo
echo "Make sure all other Termux sessions are closed."
echo
printf 'Continue with migration? [y/N] '

IFS= read -r answer || exit 1

case "$answer" in
    y|Y)
        ;;
    *)
        echo "Migration cancelled."
        exit 0
        ;;
esac

# ==========================================
# Replace old prefix
# ==========================================

echo
echo "Removing existing APT bootstrap..."

"$TOYBOX" rm -rf "$PREFIX"

echo "Activating Pacman bootstrap..."

if ! "$TOYBOX" mv "$STAGED_PREFIX" "$PREFIX"; then
    echo
    echo "ERROR: Could not activate the new bootstrap."
    echo "The staged bootstrap remains at:"
    echo "$STAGED_PREFIX"
    echo
    echo "Do not close this Failsafe session."
    exit 1
fi

# ==========================================
# Completion
# ==========================================

echo
echo "=========================================="
echo "       BOOTSTRAP SWITCH COMPLETED"
echo "=========================================="
echo
echo "The Pacman bootstrap is now installed."
echo
echo "Close this Failsafe session and reopen"
echo "Termux normally."
echo
echo "The bootstrap will initialize its second"
echo "stage on the first normal startup."
echo
echo "After initialization, verify with:"
echo
echo "    pacman --version"
echo "    pacman -Syu"
echo

FINALIZER_BODY

} > "$FINALIZER"

chmod 700 "$FINALIZER"

# ==========================================
# Preserve staged bootstrap
# ==========================================

KEEP_STAGE=1

# ==========================================
# Completion
# ==========================================

echo
echo "=========================================="
echo "       PACMAN BOOTSTRAP PREPARED"
echo "=========================================="
echo
echo "Release: $RELEASE_TAG"
echo "Architecture: $ARCH"
echo
echo "Bootstrap extracted and verified."
echo "Old Termux prefix has NOT been modified."
echo
echo "NEXT STEPS:"
echo
echo "1. Close all other Termux sessions."
echo "2. Open Termux's Failsafe session."
echo "3. Run this command:"
echo
printf '   /system/bin/sh "%s"\n' "$FINALIZER"
echo
echo "4. Confirm the migration."
echo "5. Close Failsafe and reopen Termux normally."
echo
echo "Your home directory and repository will remain."

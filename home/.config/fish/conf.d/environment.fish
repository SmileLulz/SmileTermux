# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# XDG Base Directories
# ==========================================

# User directories
set -gx XDG_CONFIG_HOME "$HOME/.config"
set -gx XDG_DATA_HOME "$HOME/.local/share"
set -gx XDG_STATE_HOME "$HOME/.local/state"
set -gx XDG_CACHE_HOME "$HOME/.cache"

# Termux system directories
if set -q TERMUX__PREFIX
    set -gx XDG_CONFIG_DIRS "$TERMUX__PREFIX/etc/xdg"
    set -gx XDG_DATA_DIRS "$TERMUX__PREFIX/share"
else
    set -gx XDG_CONFIG_DIRS "$PREFIX/etc/xdg"
    set -gx XDG_DATA_DIRS "$PREFIX/share"
end

# Create user directories
mkdir -p \
    "$XDG_CONFIG_HOME" \
    "$XDG_DATA_HOME" \
    "$XDG_STATE_HOME" \
    "$XDG_CACHE_HOME"

# ==========================================
# Environment
# ==========================================

set -gx EDITOR micro
set -gx VISUAL "$EDITOR"

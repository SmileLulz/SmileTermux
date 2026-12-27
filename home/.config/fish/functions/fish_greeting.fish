# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# Startup greeting
# ==========================================

function fish_greeting --description "Display responsive system information"
    set -l renderer "$HOME/.local/bin/lib/fastfetch-box"

    if test -f "$renderer"
        env FASTFETCH_BOX_SHELL=fish bash "$renderer"
    else if command -q fastfetch
        fastfetch --logo none
    end
end

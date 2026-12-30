# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# Theme configuration
# ==========================================

set -l theme_file "$HOME/.config/smile-termux/theme/pure.fish"

if test -r "$theme_file"
    source "$theme_file"
end

set -e theme_file

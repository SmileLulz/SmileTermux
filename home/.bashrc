# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# Environment
# ==========================================

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export EDITOR="micro"
export VISUAL="$EDITOR"

# ==========================================
# PATH
# ==========================================

export PATH="$HOME/.local/bin:$HOME/.local/bin/bin:$HOME/.local/bin/lib:$PATH"

# ==========================================
# Aliases
# ==========================================

alias upg="pkg update && pkg upgrade"
alias ls="ls -la"
alias ee="micro"
alias r="runstash"

# ==========================================
# Functions
# ==========================================

mkcd() {
    if [ "$#" -ne 1 ]; then
        echo "Usage: mkcd <directory>"
        return 1
    fi

    mkdir -p -- "$1" && cd -- "$1"
}

e() {
    if [ "$#" -ne 1 ]; then
        echo "Usage: e <file>"
        return 1
    fi

    if [ ! -f "$1" ]; then
        echo "Error: File does not exist."
        return 1
    fi

    termux-share -a edit -c text/plain "$1"
}

# ==========================================
# Startup greeting
# ==========================================

if [[ $- == *i* ]] && [[ -f "$HOME/.local/bin/lib/fastfetch-box" ]]; then
    env FASTFETCH_BOX_SHELL=bash bash "$HOME/.local/bin/lib/fastfetch-box"
fi

# ==========================================
# Prompt
# ==========================================

PS1='\u@\h:\w\$ '

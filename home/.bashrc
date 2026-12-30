# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# XDG Base Directories
# ==========================================

# User directories
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Termux system directories
export XDG_CONFIG_DIRS="${XDG_CONFIG_DIRS:-$PREFIX/etc/xdg}"
export XDG_DATA_DIRS="${XDG_DATA_DIRS:-$PREFIX/share}"

# Create user directories
mkdir -p -- \
    "$XDG_CONFIG_HOME" \
    "$XDG_DATA_HOME" \
    "$XDG_STATE_HOME" \
    "$XDG_CACHE_HOME"

# ==========================================
# Environment
# ==========================================

export EDITOR="micro"
export VISUAL="$EDITOR"

# ==========================================
# PATH
# ==========================================

export PATH="$HOME/.local/bin:$HOME/.local/lib:$PATH"

# ==========================================
# Aliases
# ==========================================

alias upg="pkg update && pkg upgrade"

alias ls='eza -al --color=always --group-directories-first --icons=always'
alias la='eza -a --color=always --group-directories-first --icons=always'
alias ll='eza -l --color=always --group-directories-first --icons=always'
alias lt='eza -aT --color=always --group-directories-first --icons=always'

alias e="micro"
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

# ==========================================
# Startup greeting
# ==========================================

if [[ $- == *i* ]] && [[ -f "$HOME/.local/lib/fastfetch-box" ]]; then
    env FASTFETCH_BOX_SHELL=bash bash "$HOME/.local/lib/fastfetch-box"
fi

# ==========================================
# Prompt
# ==========================================

PS1='\u@\h:\w \[\e[31m\]❯\[\e[0m\] '

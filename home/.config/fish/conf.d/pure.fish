# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# Pure prompt configuration
# ==========================================

# Prompt symbol
set --global pure_symbol_prompt '❯'

# Two-line prompt
set --global pure_enable_single_line_prompt false

# Working directory
set --global pure_begin_prompt_with_current_directory true
set --global pure_shorten_prompt_current_directory_length 0
set --global pure_truncate_prompt_current_directory_keeps 0

# Git information
set --global pure_enable_git true

# Command execution duration (seconds)
set --global pure_threshold_command_duration 5

# Disable remote update checks
set --global pure_check_for_new_release false

# Container detection
set --global pure_enable_container_detection false

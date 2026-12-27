# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

function mkcd --description "Create a directory and enter it"
    if test (count $argv) -ne 1
        echo "Usage: mkcd <directory>"
        return 1
    end

    mkdir -p -- "$argv[1]"
    and cd -- "$argv[1]"
end

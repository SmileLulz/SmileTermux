# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

function e --description "Edit a file using an external application"
    if test (count $argv) -ne 1
        echo "Usage: e <file>"
        return 1
    end

    if not test -f "$argv[1]"
        echo "Error: File does not exist."
        return 1
    end

    termux-share -a edit -c text/plain "$argv[1]"
end

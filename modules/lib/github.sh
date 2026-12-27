# SPDX-License-Identifier: GPL-3.0-only
# Copyright (C) 2026 SmileLulz

# ==========================================
# GitHub curl retry policy
# ==========================================

github_curl_retryable() {
    case "$1" in
        5|6|7|16|18|28|35|52|55|56|92)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# ==========================================
# GitHub-aware curl
# ==========================================

github_curl() (
    local -a ips=(
        140.82.112.3
        140.82.114.3
        140.82.114.4
        4.225.11.194
    )

    local attempts=0
    local ip
    local status
    local tmp

    tmp="$(mktemp -d)"
    trap 'rm -rf -- "$tmp"' EXIT

    while true; do
        for ip in "${ips[@]}"; do
            attempts=$((attempts + 1))

            printf 'github_curl: try %d -> %s\n' \
                "$attempts" "$ip" >&2

            if command curl -4 -sS \
                --connect-timeout 5 \
                --max-time 0 \
                --speed-limit 1 \
                --speed-time 30 \
                --resolve "github.com:443:$ip" \
                "$@" \
                > "$tmp/stdout" \
                2> "$tmp/stderr"; then

                cat "$tmp/stdout"
                cat "$tmp/stderr" >&2
                exit 0
            else
                status=$?
                cat "$tmp/stderr" >&2

                if ! github_curl_retryable "$status"; then
                    echo "Error: Non-retryable curl failure ($status)." >&2
                    exit "$status"
                fi
            fi
        done
    done
)

# ==========================================
# GitHub multi-host curl
# ==========================================

github_curl_multi() (
    local curl_bin="${GITHUB_REAL_CURL:?GITHUB_REAL_CURL is required}"
    local temp_dir
    local attempt=0
    local api_ip codeload_ip
    local status

    local -a api_ips=(
        140.82.121.6
        20.207.73.85
        20.200.245.245
    )

    local -a codeload_ips=(
        140.82.121.9
        20.200.245.246
    )

    # --------------------------------------
    # Check destination
    # --------------------------------------

    local is_github=false
    local arg

    for arg in "$@"; do
        case "$arg" in
            https://api.github.com/*|\
            https://codeload.github.com/*)
                is_github=true
                break
                ;;
        esac
    done

    if [[ "$is_github" != true ]]; then
        exec "$curl_bin" "$@"
    fi

    # --------------------------------------
    # Temporary output storage
    # --------------------------------------

    temp_dir="$(mktemp -d)"
    trap 'rm -rf -- "$temp_dir"' EXIT

    # --------------------------------------
    # Retry with IP rotation
    # --------------------------------------

    while true; do
        for api_ip in "${api_ips[@]}"; do
            for codeload_ip in "${codeload_ips[@]}"; do
                attempt=$((attempt + 1))

                printf \
                    'github_curl: try %d -> API=%s CODELOAD=%s\n' \
                    "$attempt" "$api_ip" "$codeload_ip" >&2

                if "$curl_bin" --disable -4 -sS \
                    --connect-timeout 5 \
                    --max-time 0 \
                    --speed-limit 1 \
                    --speed-time 30 \
                    --resolve "api.github.com:443:$api_ip" \
                    --resolve "codeload.github.com:443:$codeload_ip" \
                    "$@" \
                    > "$temp_dir/stdout" \
                    2> "$temp_dir/stderr"; then

                    cat "$temp_dir/stdout"
                    cat "$temp_dir/stderr" >&2
                    return 0
                else
                    status=$?
                    cat "$temp_dir/stderr" >&2

                    if ! github_curl_retryable "$status"; then
                        echo "Error: Non-retryable curl failure ($status)." >&2
                        return "$status"
                    fi
                fi
            done
        done
    done
)

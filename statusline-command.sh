#!/usr/bin/env bash
set -Eeuo pipefail
# Claude Code statusline: context / 5h / 7d usage % from stdin JSON on the left, model + effort on the right.

error_handler() {
    printf 'statusline: line %s: %s exited %s\n' "$2" "$3" "$1" >&2
}
trap 'error_handler "$?" "${LINENO}" "${BASH_COMMAND}"' ERR

# Print a reset time (epoch s/ms or ISO 8601) in local time using strftime format $2; nonzero if unparsable.
reset_label() {
    local v=$1 fmt=$2 n out
    if [[ "$v" =~ ^([0-9]{1,13})(\.[0-9]+)?$ ]]; then
        n=$((10#${BASH_REMATCH[1]}))
        [[ "$n" -gt 999999999999 ]] && n=$((n / 1000))
        out=$(LC_ALL=C date -d "@$n" "+$fmt" 2>/dev/null) || out=$(LC_ALL=C date -r "$n" "+$fmt" 2>/dev/null) || return 1
    elif [[ "$v" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}[T\ ][0-9]{2}:[0-9]{2}(:[0-9]{2})?(\.[0-9]+)?(Z|[+-][0-9]{2}:?[0-9]{2})?$ ]]; then
        out=$(LC_ALL=C date -d "$v" "+$fmt" 2>/dev/null) || {
            # BSD date: -j -f wants "YYYY-MM-DD HH:MM:SS +ZZZZ" (no fraction, no Z, no tz colon).
            local iso=${v/Z/+00:00}
            iso=$(printf '%s' "$iso" | sed -E 's/T/ /; s/\.[0-9]+//; s/^([^ ]+ [0-9]{2}:[0-9]{2})([+-]|$)/\1:00\2/; s/([+-][0-9]{2}):?([0-9]{2})$/ \1\2/')
            local ifmt='%Y-%m-%d %H:%M:%S %z'
            [[ "$iso" =~ [+-][0-9]{4}$ ]] || ifmt='%Y-%m-%d %H:%M:%S'
            out=$(LC_ALL=C date -j -f "$ifmt" "$iso" "+$fmt" 2>/dev/null) || return 1
        }
    else
        return 1
    fi
    printf '%s' "$out"
}

main() {
    local input
    input=$(cat)

    local -a vals
    mapfile -t vals < <(echo "$input" | jq -r 'def rs: if type == "string" or type == "number" then tostring | gsub("[\\r\\n]"; " ") else "" end; .context_window.used_percentage // "", .rate_limits.five_hour.used_percentage // "", .rate_limits.seven_day.used_percentage // "", .model.display_name // "", .effort.level // "", (.rate_limits.five_hour.resets_at | rs), (.rate_limits.seven_day.resets_at | rs)' 2>/dev/null || true)

    local ctx=${vals[0]:-}
    local five=${vals[1]:-}
    local week=${vals[2]:-}
    local model=${vals[3]:-}
    local effort=${vals[4]:-}
    local five_reset=${vals[5]:-}
    local week_reset=${vals[6]:-}

    # ctx is the only bold segment; session/weekly stay dim (not bold).
    # A non-numeric value drops only its own segment instead of aborting the line under set -e.
    local -a parts=()
    local seg when
    if [[ -n "$ctx" ]] && seg=$(printf '\033[1mctx %.0f%%\033[0m' "$ctx" 2>/dev/null); then parts+=("$seg"); fi
    when=""
    if [[ -n "$five_reset" ]] && when=$(reset_label "$five_reset" '%H:%M'); then when=" ($when)"; else when=""; fi
    if [[ -n "$five" ]] && seg=$(printf '\033[2msession %.0f%%%s\033[0m' "$five" "$when" 2>/dev/null); then parts+=("$seg"); fi
    if [[ -n "$week_reset" ]] && when=$(reset_label "$week_reset" '%a %H:%M'); then when=" ($when)"; else when=""; fi
    if [[ -n "$week" ]] && seg=$(printf '\033[2mweekly %.0f%%%s\033[0m' "$week" "$when" 2>/dev/null); then parts+=("$seg"); fi

    local sep=$'\033[2m|\033[0m'

    local left=""
    local p
    for p in "${parts[@]}"; do
        if [[ -z "$left" ]]; then
            left="$p"
        else
            left="$left $sep $p"
        fi
    done

    local right=""
    [[ -n "$model" ]] && right=$'\033[2m'"$model"$'\033[0m'
    if [[ -n "$effort" ]]; then
        effort=$'\033[2m'"$effort"$'\033[0m'
        if [[ -n "$right" ]]; then
            right="$right $sep $effort"
        else
            right="$effort"
        fi
    fi

    if [[ -z "$right" ]]; then
        printf '%s' "$left"
        return 0
    fi

    local cols
    cols=$(tput cols 2>/dev/null || echo 0)
    if [[ "$cols" -gt 0 ]]; then
        # Right-align using visible (escape-stripped) lengths.
        local left_len right_len pad
        left_len=$(printf '%s' "$left" | sed 's/\x1b\[[0-9;]*m//g' | wc -m)
        right_len=$(printf '%s' "$right" | sed 's/\x1b\[[0-9;]*m//g' | wc -m)
        # Claude Code indents the statusline by a few columns, so a full-width
        # line gets truncated by the renderer — reserve a margin.
        pad=$((cols - left_len - right_len - 4))
        [[ "$pad" -lt 1 ]] && pad=1
        printf '%s%*s%s' "$left" "$pad" "" "$right"
    elif [[ -n "$left" ]]; then
        printf '%s %s %s' "$left" "$sep" "$right"
    else
        printf '%s' "$right"
    fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi

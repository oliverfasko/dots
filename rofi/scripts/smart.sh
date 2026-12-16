#!/usr/bin/env bash
# Rofi script mode used as the first mode of combi (combi-modi: smart,drun).
# Custom input (text that doesn't match an app) is handed to this script:
#   - URLs            -> open in Firefox
#   - math / "=expr"  -> evaluated with qalc, result shown in rofi (Enter copies it)
#   - anything else   -> run as a command (what drun would normally do)

input="$1"

# Nothing typed / initial call: list no entries of our own.
[ -z "$input" ] && exit 0

detach() { setsid -f "$@" >/dev/null 2>&1 </dev/null; }

# Selected the result row -> copy the value to the clipboard.
if [ "$ROFI_RETV" = 1 ] && [ -n "$ROFI_INFO" ]; then
    if command -v xclip >/dev/null; then
        printf '%s' "$ROFI_INFO" | setsid -f xclip -selection clipboard >/dev/null 2>&1
        notify-send -t 2000 "Copied" "$ROFI_INFO" >/dev/null 2>&1 &
    else
        notify-send -t 4000 "Result" "$ROFI_INFO (install xclip to copy)" >/dev/null 2>&1 &
    fi
    exit 0
fi

trimmed="$(printf '%s' "$input" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

# --- URL -------------------------------------------------------------------
if [[ "$trimmed" =~ ^(https?|ftp|file)://[^[:space:]]+$ ]]; then
    detach firefox "$trimmed"; exit 0
fi
if [[ "$trimmed" =~ ^(www\.)?[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}(:[0-9]+)?(/[^[:space:]]*)?$ ]]; then
    detach firefox "https://$trimmed"; exit 0
fi

# --- Math --------------------------------------------------------------------
expr=""
if [[ "$trimmed" == =* ]]; then
    expr="${trimmed#=}"                       # "=..." forces qalc (units, conversions...)
elif [[ "$trimmed" =~ [0-9] ]] && [[ "$trimmed" =~ [-+*/^%!×÷] || "$trimmed" =~ ^[a-z]+\( ]] \
     && [[ "$trimmed" =~ ^[0-9a-zA-Z\ .,+*/^%!()×÷-]+$ ]]; then
    expr="$trimmed"
fi

if [ -n "$expr" ]; then
    result="$(qalc -t -- "$expr" 2>/dev/null | tail -n1)"
    if [ -n "$result" ]; then
        esc() { printf '%s' "$1" | sed 's/&/\&amp;/g;s/</\&lt;/g;s/>/\&gt;/g'; }
        printf '\0message\x1f<b>%s</b> = <b>%s</b>   <i>(Enter to copy)</i>\n' "$(esc "$expr")" "$(esc "$result")"
        printf '\0markup-rows\x1ffalse\n'
        printf '\0keep-filter\x1ftrue\n'
        printf '%s = %s\0info\x1f%s\x1ficon\x1faccessories-calculator\n' "$trimmed" "$result" "$result"
        exit 0
    fi
fi

# --- Fallback: run as a command ------------------------------------------------
detach sh -c "$trimmed"
exit 0

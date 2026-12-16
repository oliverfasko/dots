#!/usr/bin/env bash
# Rofi script mode used as the first mode of combi (combi-modi: smart,drun).
# Custom input (text that doesn't match an app) is handed to this script:
#   - URLs            -> open in Firefox
#   - math / "=expr"  -> evaluated with qalc, result shown in rofi (Enter copies it)
#   - "!t text"       -> translate to English ("!t:sk text" for another language);
#                        shown in rofi if translate-shell (trans) is installed,
#                        otherwise opens Google Translate in Firefox
#   - anything else   -> run as a command (what drun would normally do)

input="$1"

# Nothing typed / initial call: list no entries of our own.
[ -z "$input" ] && exit 0

detach() { setsid -f "$@" >/dev/null 2>&1 </dev/null; }

esc() { printf '%s' "$1" | sed 's/&/\&amp;/g;s/</\&lt;/g;s/>/\&gt;/g'; }
urlencode() { python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1], safe=""))' "$1"; }

# Selected one of our rows. ROFI_INFO is "url:<url>" or "copy:<text>".
if [ "$ROFI_RETV" = 1 ] && [ -n "$ROFI_INFO" ]; then
    case "$ROFI_INFO" in
        url:*) detach firefox "${ROFI_INFO#url:}" ;;
        copy:*)
            value="${ROFI_INFO#copy:}"
            if command -v xclip >/dev/null; then
                # setsid + redirects: xclip stays alive to own the clipboard and
                # must not hold rofi's pipe open, or rofi hangs with the keyboard grabbed.
                printf '%s' "$value" | setsid -f xclip -selection clipboard >/dev/null 2>&1
                notify-send -t 2000 "Copied" "$value" >/dev/null 2>&1 &
            else
                notify-send -t 4000 "Result" "$value (install xclip to copy)" >/dev/null 2>&1 &
            fi ;;
    esac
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

# --- Translate: "!t text" or "!t:<lang> text" --------------------------------
if [[ "$trimmed" =~ ^!t(:([A-Za-z-]+))?[[:space:]]+(.+)$ ]]; then
    lang="${BASH_REMATCH[2]:-en}"
    text="${BASH_REMATCH[3]}"
    gurl="https://translate.google.com/?sl=auto&tl=$lang&op=translate&text=$(urlencode "$text")"
    if command -v trans >/dev/null; then
        out="$(timeout 10 trans -brief -no-ansi ":$lang" "$text" 2>/dev/null | paste -sd ' ')"
    fi
    if [ -n "$out" ]; then
        printf '\0message\x1f%s → <b>%s</b>\n' "$(esc "$text")" "$(esc "$out")"
        printf '\0markup-rows\x1ffalse\n'
        printf '%s\0info\x1fcopy:%s\x1ficon\x1faccessories-dictionary\n' "$out" "$out"
        printf 'Open in Google Translate\0info\x1furl:%s\x1ficon\x1ffirefox\n' "$gurl"
    else
        detach firefox "$gurl"
    fi
    exit 0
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
        printf '\0message\x1f<b>%s</b> = <b>%s</b>   <i>(Enter to copy)</i>\n' "$(esc "$expr")" "$(esc "$result")"
        printf '\0markup-rows\x1ffalse\n'
        printf '\0keep-filter\x1ftrue\n'
        printf '%s = %s\0info\x1f%s\x1ficon\x1faccessories-calculator\n' "$trimmed" "$result" "copy:$result"
        exit 0
    fi
fi

# --- Fallback: run as a command ------------------------------------------------
detach sh -c "$trimmed"
exit 0

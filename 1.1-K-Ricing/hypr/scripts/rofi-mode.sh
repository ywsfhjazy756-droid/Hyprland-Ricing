#!/usr/bin/env bash
# rofi script mode: print one category from the cache, or launch the selection.
# Kept in pure bash because rofi runs it once per tab every time it opens.
category=${1:-All}
cache="${XDG_CACHE_HOME:-$HOME/.cache}/kricing/apps"

if [[ ${ROFI_RETV:-0} == 0 ]]; then
    cat "$cache/$category.rofi" 2>/dev/null
    exit 0
fi

# Detach completely: rofi waits for anything still holding its pipe.
case ${ROFI_INFO:-} in
    desktop:*) setsid -f gio launch "${ROFI_INFO#desktop:}" >/dev/null 2>&1 </dev/null ;;
    cmd:*) setsid -f sh -c "${ROFI_INFO#cmd:}" >/dev/null 2>&1 </dev/null ;;
esac

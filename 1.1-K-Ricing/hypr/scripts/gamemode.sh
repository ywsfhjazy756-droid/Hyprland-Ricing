#!/usr/bin/env bash
# Toggle "game mode": no blur, gaps, rounding, animations or desktop widgets,
# plus the performance power profile.
# The flag file lets the shell show the current state.
flag="${XDG_RUNTIME_DIR:-/tmp}/kricing-gamemode"

if [[ -e $flag ]]; then
    rm -f "$flag"
    hyprctl reload >/dev/null
    "$(dirname "$0")/widgets.py" start
    powerprofilesctl set balanced 2>/dev/null
    notify-send -a "K-Ricing" "Game mode off" "Effects are back."
else
    : >"$flag"
    "$(dirname "$0")/widgets.py" stop
    hyprctl eval 'hl.config({ animations = { enabled = false }, decoration = { rounding = 0, blur = { enabled = false } }, general = { gaps_in = 0, gaps_out = 0, border_size = 1 } })' >/dev/null
    powerprofilesctl set performance 2>/dev/null
    notify-send -a "K-Ricing" "Game mode on" "Blur, gaps and animations are off."
fi

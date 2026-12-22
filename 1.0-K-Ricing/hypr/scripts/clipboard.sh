#!/usr/bin/env bash
# Clipboard history (SUPER+V): pick an entry and it is copied again.
theme="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/kricing/clipboard.rasi"
pkill -x rofi && exit 0

choice=$(cliphist list | rofi -no-config -dmenu -i -p "" -theme "$theme") || exit 0
[[ -n $choice ]] && cliphist decode <<<"$choice" | wl-copy

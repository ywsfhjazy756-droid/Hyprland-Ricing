#!/usr/bin/env bash
# screenshot.sh screen|area  -> saves to ~/Pictures/Screenshots and copies it
dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"

if [[ ${1:-screen} == area ]]; then
    geometry=$(slurp) || exit 0 # cancelled with Esc
    grim -g "$geometry" "$file" || exit 1
else
    grim "$file" || exit 1
fi

wl-copy --type image/png <"$file"
notify-send -a "Screenshot" -i "$file" "Screenshot saved" "Copied to the clipboard"

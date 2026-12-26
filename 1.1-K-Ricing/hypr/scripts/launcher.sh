#!/usr/bin/env bash
# The app launcher (SUPER+D): a rofi grid with category tabs.
scripts=$(dirname "$(readlink -f "$0")")
config="${XDG_CONFIG_HOME:-$HOME/.config}/rofi/kricing"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/kricing/apps"

pkill -x rofi && exit 0 # pressing the shortcut again closes it

[[ -s $cache/All.rofi ]] || "$scripts/apps-cache.py"
count=$(cat "$cache/count" 2>/dev/null || echo 0)

modes=""
for category in All Games Internet System Development Media; do
    modes+="$category:$scripts/rofi-mode.sh $category,"
done

info="$count Apps installed | Workspaces: 1-4"
footer="⌘  [Enter] Launch    |    [Tab] Navigate    |    [Esc] Close    |    ${USER}@$(cat /etc/hostname 2>/dev/null || uname -n)"

rofi -no-config \
    -theme "$config/launcher.rasi" \
    -modes "${modes%,}" -show All \
    -show-icons -eh 2 \
    -theme-str "textbox-info { content: \"$info\"; } textbox-footer { content: \"$footer\"; }" \
    -theme-str "icon-search { filename: \"${XDG_DATA_HOME:-$HOME/.local/share}/kricing/icons/search.svg\"; }"

# Refresh the list in the background so new apps show up next time.
"$scripts/apps-cache.py" >/dev/null 2>&1 &

local lib = require("modules.lib")
local S = lib.settings()
local scripts = lib.scripts

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user start hyprpolkitagent") -- password prompts
    hl.exec_cmd("qs -c kricing -d") -- bar, panels, notifications, wallpaper
    hl.exec_cmd("hyprsunset --identity") -- night light (off until enabled)
    hl.exec_cmd(scripts .. "/idle.sh")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd(scripts .. "/apps-cache.py") -- launcher list

    -- Programs added in Settings > Apps & Startup
    for _, command in ipairs(S.autostart or {}) do
        hl.exec_cmd(command)
    end
end)

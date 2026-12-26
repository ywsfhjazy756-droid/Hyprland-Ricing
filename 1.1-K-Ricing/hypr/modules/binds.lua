-- Every bind has a description: Settings > Keyboard & Shortcuts lists them.
local lib = require("modules.lib")
local S = lib.settings()

local mod = "SUPER"
local scripts = lib.scripts
local shell = "qs ipc -c kricing call " -- talk to the Quickshell bar/panels

local function bind(keys, dispatcher, description, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, dispatcher, opts)
end

local function run(cmd)
    return hl.dsp.exec_cmd(cmd)
end

-- Apps
bind(mod .. " + Return", run(S.terminal), "Open terminal")
bind(mod .. " + C", run(S.terminal), "Open terminal")
bind(mod .. " + D", run(scripts .. "/launcher.sh"), "App launcher")
bind(mod .. " + Space", run(scripts .. "/launcher.sh"), "App launcher")
-- Its own class, so the floating rule for plain terminals leaves it tiled
local yazi = S.terminal == "kitty" and "kitty --class yazi -e yazi" or S.terminal .. " -e yazi"
bind(mod .. " + E", run(yazi), "Files (yazi)")
bind(mod .. " + SHIFT + E", run(S.file_manager), "Files (Thunar)")
bind(mod .. " + B", run(S.browser), "Web browser")
bind(mod .. " + V", run(scripts .. "/clipboard.sh"), "Clipboard history")

-- Shell panels
bind(mod .. " + W", run(shell .. "panels toggle wallpaper"), "Wallpaper picker")
bind(mod .. " + SHIFT + W", run(scripts .. "/widgets.py toggle"), "Hide/show desktop widgets")
bind(mod .. " + A", run(shell .. "panels toggle control"), "Control center")
bind(mod .. " + N", run(shell .. "panels toggle notifications"), "Notifications")
bind(mod .. " + I", run(shell .. "settings toggle"), "Settings")
bind(mod .. " + slash", run(shell .. "settings open keyboard"), "Show all shortcuts")

-- Session
-- Tapping SUPER on its own opens the power menu. SUPER + another key doesn't.
for _, key in ipairs({ "SUPER_L", "SUPER_R" }) do
    bind(mod .. " + " .. key, run(shell .. "panels toggle power"), "Power menu", { release = true })
end
bind(mod .. " + L", run("pidof hyprlock || hyprlock"), "Lock screen")
bind(mod .. " + SHIFT + M", hl.dsp.exit(), "Log out of Hyprland")
bind(mod .. " + G", run(scripts .. "/gamemode.sh"), "Game mode (no blur/gaps)")

-- Windows
bind(mod .. " + Q", hl.dsp.window.close(), "Close window")
bind(mod .. " + T", hl.dsp.window.float({ action = "toggle" }), "Toggle floating")
bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Fullscreen")
bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized" }), "Maximize")
bind(mod .. " + J", hl.dsp.layout("togglesplit"), "Toggle split direction")

for key, direction in pairs({ left = "left", right = "right", up = "up", down = "down" }) do
    bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }), "Focus " .. direction)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }), "Move window " .. direction)
end

bind(mod .. " + mouse:272", hl.dsp.window.drag(), "Drag window", { mouse = true })
bind(mod .. " + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

-- Workspaces
for i = 1, 10 do
    local key = i % 10 -- 10 lives on the 0 key
    bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }), "Workspace " .. i)
    bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), "Move window to workspace " .. i)
end
bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
bind(mod .. " + S", hl.dsp.workspace.toggle_special("scratch"), "Scratchpad")
bind(mod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:scratch" }), "Move window to scratchpad")

-- Screenshots
bind("Print", run(scripts .. "/screenshot.sh screen"), "Screenshot (screen)")
bind("SHIFT + Print", run(scripts .. "/screenshot.sh area"), "Screenshot (area)")
bind(mod .. " + SHIFT + S", run(scripts .. "/screenshot.sh area"), "Screenshot (area)")

-- Media keys (volume changes pop the OSD automatically)
local held = { locked = true, repeating = true } -- also works on the lock screen
bind("XF86AudioRaiseVolume", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), "Volume up", held)
bind("XF86AudioLowerVolume", run("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), "Volume down", held)
bind("XF86AudioMute", run("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), "Mute", { locked = true })
bind("XF86AudioMicMute", run("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), "Mute microphone", { locked = true })
bind("XF86MonBrightnessUp", run("brightnessctl -q set 5%+; " .. shell .. "osd brightness"), "Brightness up", held)
bind("XF86MonBrightnessDown", run("brightnessctl -q -n2 set 5%-; " .. shell .. "osd brightness"), "Brightness down", held)
bind("XF86AudioNext", run("playerctl next"), "Next track", { locked = true })
bind("XF86AudioPrev", run("playerctl previous"), "Previous track", { locked = true })
bind("XF86AudioPlay", run("playerctl play-pause"), "Play / pause", { locked = true })
bind("XF86AudioPause", run("playerctl play-pause"), "Play / pause", { locked = true })

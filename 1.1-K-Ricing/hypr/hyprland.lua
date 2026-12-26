-- ╭──────────────────────────────────────────────────────────╮
-- │  K-Ricing 1.1 · Hyprland 0.57+ (Lua config)              │
-- │  Target: Toshiba Satellite C50-A · 1366x768 · CachyOS    │
-- ╰──────────────────────────────────────────────────────────╯
-- Each module is reloaded automatically when you save it.
-- Your own tweaks: put them in modules/custom.lua (never overwritten).

require("modules.monitors")
require("modules.env")
require("modules.input")
require("modules.general")
require("modules.animations")
require("modules.binds")
require("modules.rules")
require("modules.autostart")
require("modules.widgets")

local custom = io.open(require("modules.lib").config .. "/modules/custom.lua")
if custom then
    custom:close()
    require("modules.custom")
end

-- Shared paths and the values written by the Settings app.
local M = {}

M.home = os.getenv("HOME")
M.config = (os.getenv("XDG_CONFIG_HOME") or (M.home .. "/.config")) .. "/hypr"
M.state = (os.getenv("XDG_STATE_HOME") or (M.home .. "/.local/state")) .. "/kricing"
M.scripts = M.config .. "/scripts"

-- Fallbacks used until the shell writes ~/.local/state/kricing/hypr-settings.lua
local defaults = {
    gaps_in = 5,
    gaps_out = 14,
    border_size = 2,
    rounding = 10,
    blur = true,
    animations = true,
    active_border = "rgba(d6d6d6ee)",
    inactive_border = "rgba(5a5a5a66)",
    terminal = "kitty",
    browser = "firefox",
    file_manager = "thunar",
    autostart = {},
}

local cache

function M.settings()
    if cache then
        return cache
    end
    cache = {}
    for key, value in pairs(defaults) do
        cache[key] = value
    end
    local ok, user = pcall(dofile, M.state .. "/hypr-settings.lua")
    if ok and type(user) == "table" then
        for key, value in pairs(user) do
            cache[key] = value
        end
    end
    return cache
end

return M

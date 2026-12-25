local lib = require("modules.lib")

-- Black Windows-style pointer (install.sh puts it in ~/.local/share/icons)
hl.env("XCURSOR_THEME", "KRicing-Black")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- Without this, an installed hyprcursor theme would win over ours
hl.config({ cursor = { enable_hyprcursor = false } })
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto") -- Discord, VS Code, Spotify

local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
local bin = lib.home .. "/.local/bin"
if not (":" .. path .. ":"):find(":" .. bin .. ":", 1, true) then
    hl.env("PATH", bin .. ":" .. path)
end

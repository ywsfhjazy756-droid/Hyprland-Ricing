-- Terminal widgets on workspace 1: fastfetch, clock, matrix rain and momoisay.
-- SUPER+G (game mode) stops them; turning it off brings them back.
local lib = require("modules.lib")
local scripts = lib.scripts

hl.on("hyprland.start", function()
    hl.exec_cmd(scripts .. "/widgets.py start")
    hl.exec_cmd(scripts .. "/apps-theme.py") -- colours for Zen and Vesktop
end)

-- The widgets belong to workspace 1: hide them everywhere else.
hl.on("workspace.active", function()
    local show = false
    for _, monitor in ipairs(hl.get_monitors()) do
        local workspace = monitor.active_workspace
        if workspace and workspace.id == 1 then
            show = true
        end
    end
    hl.exec_cmd('s="$XDG_RUNTIME_DIR/kricing-widgets.sock"; [ -S "$s" ] && '
        .. 'kitten @ --to "unix:$s" resize-os-window --match all --action=' .. (show and "show" or "hide"))
end)

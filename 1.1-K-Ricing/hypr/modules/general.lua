local S = require("modules.lib").settings()

hl.config({
    general = {
        gaps_in = S.gaps_in,
        gaps_out = S.gaps_out,
        border_size = S.border_size,
        layout = "dwindle",
        resize_on_border = true,
        col = {
            active_border = S.active_border,
            inactive_border = S.inactive_border,
        },
    },
    decoration = {
        rounding = S.rounding,
        rounding_power = 2,
        -- Shadows are off: the Intel HD 2500 has better things to do.
        shadow = { enabled = false },
        blur = {
            enabled = S.blur,
            size = 5,
            passes = 1,
            new_optimizations = true,
            xray = true, -- blur only the wallpaper (much cheaper)
        },
    },
    dwindle = { preserve_split = true },
    misc = {
        disable_hyprland_logo = true,
        force_default_wallpaper = 0,
        font_family = "JetBrainsMono Nerd Font",
        focus_on_activate = true,
    },
    ecosystem = { no_update_news = true, no_donation_nag = true },
    xwayland = { force_zero_scaling = true },
})

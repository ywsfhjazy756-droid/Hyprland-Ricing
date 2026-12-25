-- Window rules
hl.window_rule({ name = "no-maximize-requests", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    name = "xwayland-drag-fix",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})
-- Plain terminals (SUPER + C / Return) float in the middle of the screen
hl.window_rule({
    name = "floating-terminal",
    match = { class = "^(kitty|Alacritty|foot)$" },
    float = true,
    center = true,
    size = { "monitor_w*0.62", "monitor_h*0.70" },
})
hl.window_rule({
    name = "kricing-settings",
    match = { class = "^(org\\.quickshell)$", title = "^(System Settings)$" },
    float = true,
    center = true,
    size = { 676, 656 },
})
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
    size = { 427, 240 },
})
hl.window_rule({
    name = "file-dialogs",
    match = { title = "^(Open File|Open Folder|Save File|Save As|Select Folder)(.*)$" },
    float = true,
    center = true,
})
hl.window_rule({
    name = "small-tools",
    match = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol|nm-connection-editor|xdg-desktop-portal-gtk)$" },
    float = true,
    center = true,
})
-- Don't dim/lock the screen while something is fullscreen (games, video)
hl.window_rule({ name = "idle-inhibit-fullscreen", match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- Layer rules: frosted glass behind the panels and the launcher
hl.layer_rule({ name = "kricing-blur", match = { namespace = "^(kricing-.*|rofi)$" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ name = "kricing-no-anim", match = { namespace = "^(kricing-bar|kricing-osd|kricing-popups|kricing-wallpaper)$" }, no_anim = true })

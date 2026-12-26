-- English + Arabic, switched with Alt+Shift (the bar shows "AR" while Arabic is on).
hl.config({
    input = {
        kb_layout = "us,ara",
        kb_options = "grp:alt_shift_toggle",
        follow_mouse = 1,
        numlock_by_default = true,
        repeat_rate = 35,
        repeat_delay = 400,
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
        },
    },
})

-- Three fingers left/right: change workspace
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(005699ee)", "rgba(007accff)" }, angle = 45 },
            inactive_border = "rgba(0a0e14aa)",
        },
        layout = "dwindle",
        allow_tearing = true,
    },
    decoration = {
        rounding = 12,
        active_opacity = 0.95,
        inactive_opacity = 0.90,
        blur = { enabled = true, size = 6, passes = 3 },
    },
    dwindle = { force_split = 0, preserve_split = true },
    input = {
        follow_mouse = 1,
        sensitivity = 0,
        accel_profile = "flat",
        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            disable_while_typing = true,
            clickfinger_behavior = "clickfinger",
            scroll_factor = 1.0,
            scroll_method = "two_finger",
            tap_button_map = "lrm",
            drag_lock = false,
            middle_button_emulation = false,
        },
    },
    misc = {
        vrr = 1,
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        mouse_move_enables_dpms = true,
    },
})

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

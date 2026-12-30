hl.on("hyprland.start", function()
    for _, cmd in ipairs({
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
        "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1",
        "gnome-keyring-daemon --start --components=secrets",
        "darkman run",
        "~/.config/hypr/scripts/wallpaper.sh",
        "waybar",
        "swaync",
        "elephant",
    }) do
        hl.exec_cmd(cmd)
    end
end)

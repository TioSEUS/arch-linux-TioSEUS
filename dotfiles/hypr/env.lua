local vars = {
    XDG_CURRENT_DESKTOP = "Hyprland",
    XDG_SESSION_TYPE    = "wayland",
    XDG_SESSION_DESKTOP = "Hyprland",
    GDK_BACKEND         = "wayland,x11,*",
    SDL_VIDEODRIVER     = "wayland,x11",
    CLUTTER_BACKEND     = "wayland",
    QT_QPA_PLATFORM     = "wayland;xcb",
    QT_QPA_PLATFORMTHEME = "qt6ct",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",
    QT_AUTO_SCREEN_SCALE_FACTOR = "1",
    GTK_THEME           = "Adwaita-dark",
    XCURSOR_SIZE        = "24",
    HYPRCURSOR_SIZE     = "24",
}
for nome, valor in pairs(vars) do hl.env(nome, valor) end

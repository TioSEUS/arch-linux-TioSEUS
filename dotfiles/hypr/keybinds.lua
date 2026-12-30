local mod = "SUPER"
local function exec(tecla, cmd, opts) hl.bind(tecla, hl.dsp.exec_cmd(cmd), opts) end

hl.bind(mod .. " + Q", hl.dsp.window.close())
exec(mod .. " + T", "kitty")
exec(mod .. " + E", "nautilus")
exec(mod .. " + D", "walker")
hl.bind(mod .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

for i = 1, 5 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

exec(mod .. " + SHIFT + S", [[grim -g "$(slurp)" ~/Pictures/$(date +'%Y-%m-%d-%H%M%S')_screenshot.png]])

-- Teclas multimídia e brilho (notebooks)
local rep = { locked = true, repeating = true }
local lk = { locked = true }
exec("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", rep)
exec("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", rep)
exec("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", lk)
exec("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", lk)
exec("XF86MonBrightnessUp", "brightnessctl set 5%+", rep)
exec("XF86MonBrightnessDown", "brightnessctl set 5%-", rep)
exec("XF86AudioPlay", "playerctl play-pause", lk)
exec("XF86AudioNext", "playerctl next", lk)
exec("XF86AudioPrev", "playerctl previous", lk)

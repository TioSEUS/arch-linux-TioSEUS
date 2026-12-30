local function regra(nome, classe, efeitos)
    efeitos.name = nome
    efeitos.match = { class = classe }
    hl.window_rule(efeitos)
end

regra("mpv", "^(mpv)$", { float = true, center = true, size = "(monitor_w*0.7) (monitor_h*0.7)" })
regra("pavucontrol", "^(org.pulseaudio.pavucontrol|pavucontrol)$", { float = true, center = true, size = "800 500" })
regra("bluetooth", "^(blueman-manager)$", { float = true })
regra("rede", "^(nm-connection-editor)$", { float = true })
regra("polkit", "^(polkit-gnome-authentication-agent-1)$", { float = true, center = true })
regra("chrome-sem-blur", "^(google-chrome)$", { no_blur = true })

-- Jogos: tela cheia com menor latência (tearing) e sem a tela apagar
regra("jogos", "^(steam_app_.*|gamescope)$", { immediate = true, idle_inhibit = "focus" })

-- Sem transparência em jogos e vídeos
regra("opacos", "^(steam_app_.*|gamescope|mpv|vlc)$", { opaque = true })

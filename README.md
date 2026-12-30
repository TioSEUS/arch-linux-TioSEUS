# 🚀 Arch Linux TioSEUS

Dotfiles e instalador para Hyprland (configuração em Lua, 0.55+), em desktop ou notebook.

## Instalação

```bash
curl -O https://raw.githubusercontent.com/TioSEUS/arch-linux-TioSEUS/main/install.sh && bash install.sh
```

## O que é detectado
- CPU (microcode), GPU AMD / Intel / NVIDIA e notebooks híbridos
- Notebook: bateria na Waybar e no MangoHud, perfis de energia
- Desktop: o módulo de bateria fica oculto

## Jogos (opcional)
Steam, Lutris, Heroic, Prism Launcher, ProtonUp-Qt, GameMode, Gamescope e MangoHud.
Nas opções de inicialização de um jogo na Steam:

```
gamemoderun mangohud %command%
```

## Tela de login
[sddm-astronaut-theme](https://github.com/Keyitdev/sddm-astronaut-theme) (GPL-3.0) em português.
Para instalar só o tema: `bash tema-sddm.sh`

## Estrutura
```text
├── dotfiles/
│   ├── hypr/       hyprland.lua, env*.lua, monitors*.lua, teclado.lua,
│   │               userconf.lua, autostart.lua, window.lua, keybinds.lua, scripts/
│   ├── waybar/     config.jsonc, style.css, scripts/
│   ├── matugen/    config.toml, templates/
│   ├── fish/  fastfetch/  MangoHud/  kitty/
├── install.sh
├── setup.sh
└── README.md
```

## Atalhos
Super+T terminal · Super+E arquivos · Super+D menu · Super+Q fechar ·
Super+F flutuar · Super+M tela cheia · Super+Shift+S captura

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
- **Monitores: auto-detecção via `monitor-detect.sh` (usa hyprctl/wlr-randr/xrandr)**

## Monitores - Auto-detecção
O script `~/.config/hypr/scripts/monitor-detect.sh` roda automaticamente:
- Durante a instalação (`setup.sh`)
- A cada inicialização do Hyprland (`autostart.lua`)

Para regenerar manualmente:
```bash
~/.config/hypr/scripts/monitor-detect.sh > ~/.config/hypr/monitors.lua
hyprctl reload
```

⚠️ **Nota**: O arquivo `monitors-tioseus.lua` é um exemplo fixo para o setup do TioSEUS (2 monitores). A auto-detecção gera `monitors.lua` baseado no hardware atual.

## Touchpad (Notebooks)
Configuração universal em `userconf.lua`:
- `natural_scroll = true`
- `tap_to_click = true`
- `tap_button_map = "lrm"` (esquerda/meio/direita)
- `disable_while_typing = true` (evita toques acidentais ao digitar)

Se o touchpad não funcionar:
1. Verifique se o dispositivo é detectado: `libinput list-devices`
2. Veja eventos em tempo real: `libinput debug-events`
3. Alguns notebooks precisam de kernel modules extras (`i2c_hid`, `hid_multitouch`, `hid_generic`)
4. Para touchpads Elan/Synaptics problemáticos, consulte a [wiki do Arch](https://wiki.archlinux.org/title/Touchpad_Synaptics)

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

## MangoHud
Auto-detecta GPU/CPU via Vulkan. Config em `dotfiles/MangoHud/MangoHud.conf`.
Para notebooks, a bateria é exibida automaticamente (configurado no `setup.sh`).

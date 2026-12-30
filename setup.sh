#!/bin/bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

erro() { echo "❌ $*" >&2; exit 1; }
perguntar() { local r; read -rp "$1 [s/N]: " r; [[ "$r" =~ ^[sS]$ ]]; }

[ "$EUID" -ne 0 ] || erro "Rode como usuário normal (com sudo), não como root."
command -v pacman >/dev/null || erro "Este script é só para Arch Linux."
[ -d dotfiles ] || erro "Pasta dotfiles não encontrada."

echo "🚀 Instalador Inteligente TioSEUS"

# ---------- multilib (necessário para os pacotes lib32) ----------
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
    echo "📦 Ativando o repositório multilib..."
    sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    grep -q '^\[multilib\]' /etc/pacman.conf || printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a /etc/pacman.conf >/dev/null
fi
sudo pacman -Syu --noconfirm --needed pciutils git base-devel

# ---------- detecção ----------
PKGS=(); AUR=()
case "$(grep -m1 vendor_id /proc/cpuinfo || true)" in
    *GenuineIntel*) PKGS+=(intel-ucode) ;;
    *AuthenticAMD*) PKGS+=(amd-ucode) ;;
esac

NOTEBOOK=false
for b in /sys/class/power_supply/*; do
    if [ "$(cat "$b/type" 2>/dev/null)" = "Battery" ] && [ "$(cat "$b/scope" 2>/dev/null)" != "Device" ]; then
        NOTEBOOK=true
    fi
done

GPUS=$(lspci -nn | grep -E '\[03[0-9a-f]{2}\]' || true)
TEM_AMD=false; TEM_INTEL=false; TEM_NVIDIA=false; NVIDIA_TIPO=""
grep -qE '\[1002:' <<<"$GPUS" && TEM_AMD=true
grep -qE '\[8086:' <<<"$GPUS" && TEM_INTEL=true
grep -qE '\[10de:' <<<"$GPUS" && TEM_NVIDIA=true

PKGS+=(mesa lib32-mesa vulkan-icd-loader lib32-vulkan-icd-loader)
$TEM_AMD   && PKGS+=(vulkan-radeon lib32-vulkan-radeon)
$TEM_INTEL && PKGS+=(intel-media-driver vulkan-intel lib32-vulkan-intel)

if $TEM_NVIDIA; then
    # O código do chip indica a geração (TU/GA/AD/GB = Turing ou mais nova)
    linha=$(grep -m1 '\[10de:' <<<"$GPUS")
    if   grep -qE '\b(TU|GA|AD|GB)[0-9]{3}' <<<"$linha"; then NVIDIA_TIPO=open
    elif grep -qE '\b(GM|GP|GV)[0-9]{3}'    <<<"$linha"; then NVIDIA_TIPO=580
    else NVIDIA_TIPO=nouveau
    fi
    # Um pacote de cabeçalhos para cada kernel instalado (linux, lts, zen...)
    for k in /usr/lib/modules/*/pkgbase; do [ -f "$k" ] && PKGS+=("$(cat "$k")-headers"); done
    case "$NVIDIA_TIPO" in
        open) PKGS+=(nvidia-open-dkms nvidia-utils lib32-nvidia-utils egl-wayland libva-nvidia-driver) ;;
        580)  AUR+=(nvidia-580xx-dkms nvidia-580xx-utils lib32-nvidia-580xx-utils); PKGS+=(egl-wayland libva-nvidia-driver) ;;
        *)    PKGS+=(vulkan-nouveau lib32-vulkan-nouveau) ;;
    esac
    if $TEM_INTEL || $TEM_AMD; then
        [ "$NVIDIA_TIPO" != nouveau ] && PKGS+=(nvidia-prime)
    fi
fi

# ---------- perguntas ----------
echo
echo "Teclado:  1) ABNT2 (Brasil)   2) US Internacional"
read -rp "Escolha [1/2, padrão 1]: " TECLADO
AUTOLOGIN=false; perguntar "Entrar automaticamente, sem senha?" && AUTOLOGIN=true
MEUS_MONITORES=false
$NOTEBOOK || { perguntar "Usar o layout de 2 monitores do TioSEUS?" && MEUS_MONITORES=true; }

echo
echo "📋 Máquina: $($NOTEBOOK && echo notebook || echo desktop)"
echo "📋 Vídeo:"; echo "${GPUS:-  (nenhuma detectada)}"
[ -n "$NVIDIA_TIPO" ] && echo "📋 Driver NVIDIA: $NVIDIA_TIPO"
perguntar "Continuar?" || exit 0

# ---------- pacotes ----------
PKGS+=(hyprland xdg-desktop-portal-hyprland xdg-desktop-portal-gtk qt5-wayland qt6-wayland qt6ct
    waybar swaync awww matugen kitty grim slurp jq nautilus discord sddm fish mangohud fastfetch
    polkit-gnome gnome-keyring darkman networkmanager bluez bluez-utils
    pipewire pipewire-pulse pipewire-alsa pipewire-jack wireplumber pavucontrol playerctl brightnessctl
    ttf-jetbrains-mono-nerd ttf-font-awesome noto-fonts noto-fonts-emoji)
$NOTEBOOK && PKGS+=(power-profiles-daemon)
# PulseAudio e JACK2 conflitam com o PipeWire: remove antes (só o que existir)
ANTIGOS=()
for p in pulseaudio pulseaudio-alsa pulseaudio-bluetooth pulseaudio-equalizer pulseaudio-jack pulseaudio-lirc pulseaudio-zeroconf jack2; do
    grep -qx "$p" <<<"$(pacman -Qq)" && ANTIGOS+=("$p")
done
if [ "${#ANTIGOS[@]}" -gt 0 ]; then
    echo "🔁 Trocando pelo PipeWire: ${ANTIGOS[*]}"
    sudo pacman -Rdd --noconfirm "${ANTIGOS[@]}"
fi
sudo pacman -S --needed --noconfirm "${PKGS[@]}"

if ! command -v yay >/dev/null; then
    tmp=$(mktemp -d)
    git clone https://aur.archlinux.org/yay-bin.git "$tmp"
    (cd "$tmp" && makepkg -si --noconfirm)
    rm -rf "$tmp"
fi
yay -S --needed --noconfirm "${AUR[@]}" walker-bin elephant-bin elephant-desktopapplications-bin brave-bin

# ---------- dotfiles (com backup) ----------
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
for d in hypr waybar fish fastfetch MangoHud kitty matugen; do
    if [ -e "$HOME/.config/$d" ]; then
        mkdir -p "$BACKUP"; cp -a "$HOME/.config/$d" "$BACKUP/"
    fi
    mkdir -p "$HOME/.config/$d"
    cp -r "dotfiles/$d/." "$HOME/.config/$d/"
done
chmod +x "$HOME"/.config/hypr/scripts/*.sh "$HOME"/.config/waybar/scripts/*.sh
mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/.cache/matugen"

H="$HOME/.config/hypr"
$MEUS_MONITORES && cp "$H/monitors-tioseus.lua" "$H/monitors.lua"
if [ "$TECLADO" = "2" ]; then
    cp dotfiles/hypr/teclado.lua "$H/teclado.lua"
    # include "%L" mantém as demais combinações de acentos
    printf 'include "%%L"\n<dead_acute> <c> : "ç" U00E7\n<dead_acute> <C> : "Ç" U00C7\n' > "$HOME/.XCompose"
else
    echo 'hl.config({ input = { kb_layout = "br", kb_variant = "" } })' > "$H/teclado.lua"
fi

# Variáveis NVIDIA só quando ela é a única GPU (em híbridos quebram a bateria/tela)
if [[ "$NVIDIA_TIPO" =~ ^(open|580)$ ]] && ! $TEM_INTEL && ! $TEM_AMD; then
    cat > "$H/env_gpu.lua" <<'LUA'
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
LUA
fi

$NOTEBOOK && echo "battery" >> "$HOME/.config/MangoHud/MangoHud.conf"

if [ ! -f "$HOME/.cache/matugen/colors-waybar.css" ]; then
    printf '@define-color %s;\n' "primary #007acc" "secondary #005699" "on_surface #b3b1ad" "on_primary #ffffff" \
        > "$HOME/.cache/matugen/colors-waybar.css"
fi

# ---------- login e serviços ----------
sudo mkdir -p /etc/sddm.conf.d
if $AUTOLOGIN; then
    printf '[Autologin]\nUser=%s\nSession=hyprland\n' "$USER" | sudo tee /etc/sddm.conf.d/autologin.conf >/dev/null
fi
sudo systemctl enable sddm NetworkManager bluetooth
$NOTEBOOK && sudo systemctl enable power-profiles-daemon
[ "$SHELL" = /usr/bin/fish ] || sudo chsh -s /usr/bin/fish "$USER"

echo
[ -d "$BACKUP" ] && echo "💾 Configs antigas salvas em $BACKUP"
echo "🎉 Pronto! Coloque imagens em ~/Pictures/Wallpapers e rode: systemctl reboot"

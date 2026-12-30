#!/bin/bash
# Tema da tela de login: sddm-astronaut-theme (Keyitdev, GPL-3.0), em português.
set -euo pipefail
NOME=sddm-astronaut-theme
DESTINO="/usr/share/sddm/themes/$NOME"
VERSAO=abb3163c724935af888ba5ea9ac0c4f22afd8048   # versão conferida

sudo pacman -S --needed --noconfirm git sddm qt6-svg qt6-virtualkeyboard qt6-multimedia-ffmpeg

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone -q https://github.com/Keyitdev/sddm-astronaut-theme.git "$tmp/tema"
git -C "$tmp/tema" checkout -q "$VERSAO"
rm -rf "$tmp/tema/.git"

# ---------- visual TioSEUS ----------
CONF="$tmp/tema/Themes/astronaut.conf"
ajustar() { sed -i "s|^$1=.*|$1=\"$2\"|" "$CONF"; }

# Tamanhos seguem a tela real (o tema vem fixo em 1920x1080)
ajustar ScreenWidth ""
ajustar ScreenHeight ""
ajustar FontSize ""
# Painel lateral escuro, nas cores do desktop
ajustar FormPosition left
ajustar HaveFormBackground true
ajustar PartialBlur false
ajustar RoundCorners 12
ajustar HideVirtualKeyboard true
for c in FormBackgroundColor BackgroundColor DimBackgroundColor DropdownBackgroundColor; do ajustar $c "#05080f"; done
for c in LoginFieldBackgroundColor PasswordFieldBackgroundColor; do ajustar $c "#121f35"; done
for c in LoginButtonBackgroundColor HighlightBackgroundColor HighlightBorderColor DropdownSelectedBackgroundColor WarningColor; do ajustar $c "#007acc"; done
for c in HoverUserIconColor HoverPasswordIconColor HoverSystemButtonsIconsColor HoverSessionButtonTextColor; do ajustar $c "#33a1ff"; done

# Fundo do login. Para trocar: bash tema-sddm.sh nome-da-imagem.jpg
FUNDO="${1:-gargantua-black-3840x2160-9621.jpg}"
REPO="$(dirname "$(readlink -f "$0")")"
for img in "$REPO/dotfiles/wallpapers/$FUNDO" "$HOME/Pictures/Wallpapers/$FUNDO"; do
    if [ -f "$img" ]; then
        ext="${img##*.}"
        cp "$img" "$tmp/tema/Backgrounds/tioseus.$ext"
        ajustar Background "Backgrounds/tioseus.$ext"
        break
    fi
done

sudo rm -rf "$DESTINO"
sudo mkdir -p "$DESTINO" /usr/share/fonts/$NOME /etc/sddm.conf.d
sudo cp -a "$tmp/tema/." "$DESTINO/"
sudo cp -a "$tmp/tema/Fonts/." /usr/share/fonts/$NOME/
sudo chmod -R a+rX "$DESTINO" /usr/share/fonts/$NOME

# O arquivo .user sobrescreve o tema sem alterar o original
sudo tee "$DESTINO/Themes/astronaut.conf.user" >/dev/null <<'CONF'
[General]
Locale="pt_BR"
HourFormat="HH:mm"
DateFormat="d 'de' MMMM"
TranslatePlaceholderUsername="Usuário"
TranslatePlaceholderPassword="Senha"
TranslateLogin="Entrar"
TranslateLoginFailedWarning="Falha no login!"
TranslateCapslockWarning="Caps Lock está ativado"
TranslateSuspend="Suspender"
TranslateHibernate="Hibernar"
TranslateReboot="Reiniciar"
TranslateShutdown="Desligar"
TranslateSessionSelection="Sessão"
TranslateVirtualKeyboardButtonOn="Teclado virtual (ligado)"
TranslateVirtualKeyboardButtonOff="Teclado virtual (desligado)"
CONF

printf '[Theme]\nCurrent=%s\n' "$NOME" | sudo tee /etc/sddm.conf.d/tema.conf >/dev/null
printf '[General]\nInputMethod=qtvirtualkeyboard\n' | sudo tee /etc/sddm.conf.d/teclado-virtual.conf >/dev/null
echo "✅ Tema de login instalado. Ele aparece no próximo reinício."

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
DateFormat="dddd, d 'de' MMMM"
HeaderText="Bem-vindo!"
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

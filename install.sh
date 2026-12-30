#!/bin/bash
set -euo pipefail
DIR="$HOME/arch-linux-TioSEUS"
REPO="https://github.com/TioSEUS/arch-linux-TioSEUS.git"

echo "🚀 Instalador Dotfiles do TioSEUS"
command -v git >/dev/null || sudo pacman -Sy --noconfirm --needed git
if [ -d "$DIR" ]; then
    mv "$DIR" "$DIR-backup-$(date +%Y%m%d-%H%M%S)"
fi
git clone "$REPO" "$DIR"
exec bash "$DIR/setup.sh"

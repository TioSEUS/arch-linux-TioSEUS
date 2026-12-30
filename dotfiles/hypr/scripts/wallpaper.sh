#!/bin/bash
DIR="$HOME/Pictures/Wallpapers"
mkdir -p "$DIR"

if ! pgrep -x awww-daemon >/dev/null; then
    awww-daemon >/dev/null 2>&1 &
    for _ in {1..30}; do awww query >/dev/null 2>&1 && break; sleep 0.1; done
fi

PIC=$(find "$DIR" -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) | shuf -n 1)
[ -z "$PIC" ] && exit 0

awww img "$PIC" --transition-type grow --transition-pos 0.5,0.5 --transition-step 90 --transition-fps 60

matugen image "$PIC" --source-color-index 0 2>/dev/null || matugen image "$PIC" </dev/null || true
killall -SIGUSR2 waybar 2>/dev/null || true

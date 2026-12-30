#!/bin/bash
# Sem bateria de sistema (desktop) imprime vazio, e a Waybar esconde o módulo.
BASE="${POWER_SUPPLY_DIR:-/sys/class/power_supply}"
soma=0; n=0; estado=""
for b in "$BASE"/*; do
    [ "$(cat "$b/type" 2>/dev/null)" = "Battery" ] || continue
    # scope=Device = bateria de mouse, teclado, controle etc.
    [ "$(cat "$b/scope" 2>/dev/null)" = "Device" ] && continue
    cap=$(cat "$b/capacity" 2>/dev/null) || continue
    soma=$((soma + cap)); n=$((n + 1))
    s=$(cat "$b/status" 2>/dev/null)
    [[ "$s" == "Charging" || -z "$estado" ]] && estado="$s"
done
[ "$n" -eq 0 ] && { echo; exit 0; }

p=$((soma / n)); (( p > 100 )) && p=100
icones=(󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
i=$((p / 10)); (( i > 9 )) && i=9
icone=${icones[$i]}; classe=""
if [ "$estado" = "Charging" ]; then icone="󰂄"; classe="charging"
elif (( p <= 15 )); then classe="critical"
elif (( p <= 30 )); then classe="warning"
fi
printf '{"text":"%s %d%%","class":"%s","tooltip":"Bateria: %d%% (%s)"}\n' "$icone" "$p" "$classe" "$p" "$estado"

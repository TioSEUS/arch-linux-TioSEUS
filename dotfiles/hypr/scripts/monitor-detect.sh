#!/bin/bash
# Auto-detect monitors and generate Hyprland monitor config
# Uso: ./monitor-detect.sh > ~/.config/hypr/monitors.lua

set -euo pipefail

# Obter monitores conectados via hyprctl (precisa do Hyprland rodando)
# Fallback: wlr-randr ou xrandr se Hyprland não estiver rodando
get_monitors() {
    if command -v hyprctl >/dev/null 2>&1 && hyprctl monitors -j 2>/dev/null | grep -q '"name"'; then
        hyprctl monitors -j 2>/dev/null
    elif command -v wlr-randr >/dev/null 2>&1; then
        wlr-randr --json 2>/dev/null
    elif command -v xrandr >/dev/null 2>&1; then
        # Converter xrandr para JSON-like
        xrandr --query 2>/dev/null | grep -E '^( |[A-Z])' | sed 's/^[[:space:]]*//'
    else
        echo "[]"
        return 1
    fi
}

# Parse do JSON do hyprctl/wlr-randr para extrair nome, resolução preferida, posição
generate_config() {
    local json="$1"
    
    # Se não tem hyprctl/wlr-randr, usa config genérica
    if [ "$json" = "[]" ] || [ -z "$json" ]; then
        cat <<'EOF'
-- Config genérica: monitor principal auto
hl.monitor({ output = "", mode = "highrr", position = "auto", scale = "auto" })
EOF
        return
    fi

    # Usar jq se disponível para parsear JSON
    if command -v jq >/dev/null 2>&1; then
        echo "$json" | jq -r '
            .[] | 
            "OUTPUT=\(.name) MODE=\(.currentMode // "highrr") X=\(.x // 0) Y=\(.y // 0) SCALE=\(.scale // 1) WIDTH=\(.width // 1920) HEIGHT=\(.height // 1080) REFRESH=\(.refreshRate // 60)"
        ' | while IFS= read -r line; do
            eval "$line"
            if [ "$X" = "0" ] && [ "$Y" = "0" ]; then
                # Primeiro monitor (principal) - posição auto
                echo "hl.monitor({ output = \"$OUTPUT\", mode = \"$MODE\", position = \"auto\", scale = \"auto\" })"
            else
                # Monitores secundários - posição absoluta
                echo "hl.monitor({ output = \"$OUTPUT\", mode = \"${WIDTH}x${HEIGHT}@${REFRESH}\", position = \"${X}x${Y}\", scale = $SCALE })"
            fi
        done
    else
        # Fallback sem jq: config genérica
        cat <<'EOF'
-- Config genérica (instale jq para auto-detecção completa)
hl.monitor({ output = "", mode = "highrr", position = "auto", scale = "auto" })
EOF
    fi
}

main() {
    echo "-- Auto-gerado por monitor-detect.sh em $(date)"
    echo "-- Para regenerar: ~/.config/hypr/scripts/monitor-detect.sh > ~/.config/hypr/monitors.lua"
    echo ""
    
    monitors_json=$(get_monitors || echo "[]")
    generate_config "$monitors_json"
}

main "$@"
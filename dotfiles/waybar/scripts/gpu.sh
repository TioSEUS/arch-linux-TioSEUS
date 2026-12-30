#!/bin/bash
# AMD: sysfs. NVIDIA: nvidia-smi. Intel: sem leitura simples, o módulo fica oculto.
for f in /sys/class/drm/card*/device/gpu_busy_percent; do
    [ -r "$f" ] && { cat "$f"; exit 0; }
done
# Não acorda a NVIDIA suspensa de notebook híbrido (economiza bateria)
for d in /sys/bus/pci/devices/*; do
    [ "$(cat "$d/vendor" 2>/dev/null)" = "0x10de" ] || continue
    [ "$(cat "$d/power/runtime_status" 2>/dev/null)" = "suspended" ] && { echo; exit 0; }
done
if command -v nvidia-smi >/dev/null; then
    nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1
else
    echo
fi

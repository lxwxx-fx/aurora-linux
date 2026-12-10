#!/usr/bin/env bash
# Aurora Linux — tarjeta de atajos de teclado
set -euo pipefail

rofi -dmenu -i -no-custom -p "Atajos de Aurora" \
    -theme-str 'window { width: 620px; } listview { lines: 18; }' <<'EOF'
Súper + Return ······· Terminal (kitty)
Súper + R ············ Lanzador de apps
Súper + E ············ Archivos (thunar)
Súper + B ············ Navegador
Súper + Q ············ Cerrar ventana
Súper + F ············ Pantalla completa
Súper + V ············ Ventana flotante
Súper + L ············ Bloquear
Súper + N ············ Notificaciones
Súper + W ············ Cambiar fondo (animado)
Súper + T ············ Cambiar tema de color
Súper + C ············ Copiar color
Súper + 1…0 ·········· Espacio de trabajo
Súper + Mayús + 1…0 ·· Mover ventana a espacio
Súper + ` ············ Espacio mágico
Súper + Esc ·········· Menú de energía
Súper + A ············ Esta tarjeta
Impr Pant ············ Captura de región
Súper + Mayús + V ···· Historial del portapapeles
Súper + Mayús + R ···· Recargar Hyprland
EOF

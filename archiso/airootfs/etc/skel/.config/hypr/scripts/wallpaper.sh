#!/usr/bin/env bash
# ------------------------------------------------------------------
# Aurora Linux — fondo de pantalla animado.
#
#   wallpaper.sh            cambia a un fondo aleatorio
#   wallpaper.sh --init     restaura el último fondo (o uno al azar)
#   wallpaper.sh --set RUTA fija un fondo concreto
#
# Funciona con swww y con su reemplazo oficial awww (mismo CLI,
# binario renombrado). Se detecta cuál está instalado.
# ------------------------------------------------------------------
set -euo pipefail

WALL_DIR="${AURORA_WALLPAPERS:-/usr/share/backgrounds/aurora}"
CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/aurora"
CACHE_FILE="$CACHE_DIR/last-wallpaper"
mkdir -p "$CACHE_DIR"

# awww reemplazó a swww en los repos de Arch; el CLI es idéntico.
SWWW="$(command -v swww || command -v awww || true)"
DAEMON="${SWWW:+$SWWW-daemon}"

usage() {
    echo "Uso: $0 [--init | --set /ruta/imagen.png]" >&2
}

if [[ -z "$SWWW" ]]; then
    echo "aurora: instala swww o awww para cambiar el fondo animado." >&2
    exit 0
fi

start_daemon() {
    if ! pgrep -x "$(basename "$DAEMON")" >/dev/null 2>&1; then
        "$DAEMON" --format xrgb >/dev/null 2>&1 &
        for _ in {1..25}; do
            "$SWWW" query >/dev/null 2>&1 && break
            sleep 0.2
        done
    fi
}

animate() {
    "$SWWW" img "$1" \
        --transition-type grow \
        --transition-pos 0.85,0.9 \
        --transition-duration 1.2 \
        --transition-fps 60
    printf '%s\n' "$1" > "$CACHE_FILE"
}

list_walls() {
    mapfile -t walls < <(find "$WALL_DIR" -maxdepth 1 -type f \
        \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \) | sort)
    if [[ ${#walls[@]} -eq 0 ]]; then
        echo "Sin fondos en $WALL_DIR" >&2
        return 1
    fi
}

cycle() {
    list_walls || return 0
    local idx=$((RANDOM % ${#walls[@]}))
    local last=""
    [[ -s "$CACHE_FILE" ]] && last="$(<"$CACHE_FILE")"
    if [[ "$last" == "${walls[$idx]}" && ${#walls[@]} -gt 1 ]]; then
        idx=$(((idx + 1) % ${#walls[@]}))
    fi
    animate "${walls[$idx]}"
}

start_daemon

case "${1:-cycle}" in
    --init)
        if [[ -s "$CACHE_FILE" ]]; then
            last="$(<"$CACHE_FILE")"
            if [[ -f "$last" ]]; then
                animate "$last"
                exit 0
            fi
        fi
        cycle
        ;;
    --set)
        if [[ -z "${2:-}" || ! -f "${2:-}" ]]; then
            usage
            exit 1
        fi
        animate "$2"
        ;;
    --help | -h)
        usage
        ;;
    cycle | "")
        cycle
        ;;
    *)
        usage
        exit 1
        ;;
esac

#!/usr/bin/env bash
# Aurora Linux — graba la ISO a un USB. ¡BORRA EL DISPOSITIVO!
# Uso: sudo ./scripts/make-usb.sh --device /dev/sdX [--iso ruta.iso] [--yes]
set -euo pipefail
cd "$(dirname "$0")/.."

DEVICE=""
ISO="$(ls -1t out/*.iso 2>/dev/null | head -1 || true)"
ASSUME_YES=0

usage() {
    cat <<'EOF'
Uso: sudo ./scripts/make-usb.sh --device /dev/sdX [--iso ruta.iso] [--yes]

  --device   Dispositivo de bloque del USB (¡se borrará por completo!)
  --iso      ISO a grabar (por defecto, la más reciente en out/)
  --yes      No pedir confirmación escrita

Ver dispositivos: lsblk -dpno NAME,SIZE,MODEL
EOF
}

while (($#)); do
    case "$1" in
        --device) DEVICE="${2:-}"; shift 2 ;;
        --iso) ISO="${2:-}"; shift 2 ;;
        --yes) ASSUME_YES=1; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Opción desconocida: $1" >&2; usage; exit 1 ;;
    esac
done

if [[ $EUID -ne 0 ]]; then
    exec sudo bash "$0" "$@"
fi

[[ -n "$DEVICE" && -b "$DEVICE" ]] || { echo "✗ --device debe ser un dispositivo de bloque válido." >&2; exit 1; }
[[ -n "$ISO" && -f "$ISO" ]] || { echo "✗ ISO no encontrada: $ISO" >&2; exit 1; }

ROOT_SRC="$(findmnt -n -o SOURCE / || true)"
ROOT_DISK="$(lsblk -no PKNAME "$ROOT_SRC" 2>/dev/null || true)"
TARGET_DISK="$(lsblk -no PKNAME "$DEVICE" 2>/dev/null || true)"
[[ -z "$TARGET_DISK" ]] && TARGET_DISK="$(basename "$DEVICE")"

if [[ -n "$ROOT_DISK" && "$TARGET_DISK" == "$ROOT_DISK" ]]; then
    echo "✗ $DEVICE contiene el sistema en ejecución. Abortando." >&2
    exit 1
fi

if [[ -n "$(lsblk -nlo MOUNTPOINTS "$DEVICE")" ]]; then
    echo "✗ Hay particiones montadas en $DEVICE. Desmóntalas y reintenta." >&2
    exit 1
fi

echo
echo "  ISO:      $ISO"
echo "  DESTINO:"
lsblk -dpno NAME,SIZE,MODEL "$DEVICE"
echo
echo "  ⚠ TODO el contenido de $DEVICE se perderá."

if [[ "$ASSUME_YES" -ne 1 ]]; then
    read -rp '  Escribe BORRAR para continuar: ' CONFIRM
    [[ "$CONFIRM" == "BORRAR" ]] || { echo "Cancelado."; exit 1; }
fi

echo "▸ Grabando…"
dd if="$ISO" of="$DEVICE" bs=4M status=progress oflag=sync conv=fsync
sync
echo "✓ Listo. Expulsa el USB de forma segura."

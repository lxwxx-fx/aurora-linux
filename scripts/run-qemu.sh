#!/usr/bin/env bash
# Aurora Linux — prueba la ISO en QEMU
# Uso: ./scripts/run-qemu.sh           (UEFI)
#      ./scripts/run-qemu.sh --bios    (BIOS)
set -euo pipefail
cd "$(dirname "$0")/.."

BIOS=0
[[ "${1:-}" == "--bios" ]] && BIOS=1

ISO="$(ls -1t out/*.iso 2>/dev/null | head -1 || true)"
if [[ -z "$ISO" ]]; then
    echo "✗ No hay ISO en out/. Ejecuta primero: sudo ./build.sh" >&2
    exit 1
fi

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "✗ Falta qemu. Instálalo: sudo pacman -S qemu-full" >&2
    exit 1
fi

ARGS=(
    -m 4096
    -smp 4
    -drive "file=$ISO,media=cdrom,readonly=on"
    -boot d
    -netdev user,id=net0
    -device virtio-net,netdev=net0
)

if [[ "$BIOS" -eq 1 ]]; then
    ARGS+=(-vga virtio)
else
    CODE="$(find /usr/share/edk2* -iname 'OVMF_CODE*.fd' 2>/dev/null | head -1)"
    VARS_TEMPLATE="$(find /usr/share/edk2* -iname 'OVMF_VARS*.fd' 2>/dev/null | head -1)"
    if [[ -z "$CODE" || -z "$VARS_TEMPLATE" ]]; then
        echo "✗ Falta edk2-ovmf: sudo pacman -S edk2-ovmf" >&2
        exit 1
    fi
    VARS="$(mktemp --suffix=-OVMF_VARS.fd)"
    cp "$VARS_TEMPLATE" "$VARS"
    trap 'rm -f "$VARS"' EXIT
    ARGS+=(
        -drive "if=pflash,format=raw,readonly=on,file=$CODE"
        -drive "if=pflash,format=raw,file=$VARS"
    )
fi

if [[ -w /dev/kvm ]]; then
    ARGS+=(-enable-kvm -cpu host)
else
    echo "⚠ /dev/kvm no disponible: la VM será muy lenta."
    ARGS+=(-cpu max)
fi

# GL es necesario para que Hyprland arranque con aceleración.
ARGS+=(-device virtio-vga-gl -display gtk,gl=on)

echo "▸ Arrancando $ISO…"
qemu-system-x86_64 "${ARGS[@]}"

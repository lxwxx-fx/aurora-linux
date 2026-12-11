#!/usr/bin/env bash
# Aurora Linux — prueba la ISO en QEMU
# Uso: ./scripts/run-qemu.sh           (UEFI)
#      ./scripts/run-qemu.sh --bios    (BIOS)
#      AURORA_QEMU_DISPLAY=sdl,gl=on ./scripts/run-qemu.sh
#      AURORA_QEMU_SAFE=1 ./scripts/run-qemu.sh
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
    echo "✗ Falta qemu." >&2
    echo "  Arch:         sudo pacman -S qemu-full" >&2
    echo "  Kali/Debian:  sudo apt install -y qemu-system-x86 qemu-system-gui" >&2
    exit 1
fi

# Busca el firmware UEFI en las rutas de Arch y de Debian/Kali.
find_firmware_all() {
    local pattern="$1" dir
    for dir in /usr/share/edk2 /usr/share/edk2-ovmf /usr/share/OVMF \
        /usr/share/ovmf /usr/share/qemu; do
        [[ -d "$dir" ]] || continue
        find "$dir" -iname "$pattern" \
            ! -iname '*snakeoil*' ! -iname '*.ms.*' -print 2>/dev/null || true
    done
}

# Busca una pareja CODE/VARS de la misma variante.
# Orden: 4M exacto, legacy exacto y, por último, cualquier otra variante.
find_ovmf_pair() {
    local code_pattern code vars
    for code_pattern in 'OVMF_CODE_4M.fd' 'OVMF_CODE.fd' 'OVMF_CODE*.fd'; do
        while IFS= read -r code; do
            [[ -n "$code" ]] || continue
            vars="${code//CODE/VARS}"
            if [[ -f "$vars" ]]; then
                OVMF_PAIR=("$code" "$vars")
                return 0
            fi
        done < <(find_firmware_all "$code_pattern")
    done
    return 1
}

ARGS=(
    -m 4096
    -smp 2
    -drive "file=$ISO,media=cdrom,readonly=on"
    -boot d
    -netdev "user,id=net0"
    -device "virtio-net,netdev=net0"
)

if [[ "$BIOS" -eq 0 ]]; then
    if ! find_ovmf_pair; then
        echo "✗ Falta el firmware UEFI (OVMF)." >&2
        echo "  Arch:         sudo pacman -S edk2-ovmf" >&2
        echo "  Kali/Debian:  sudo apt install -y ovmf" >&2
        exit 1
    fi
    CODE="${OVMF_PAIR[0]}"
    VARS_TEMPLATE="${OVMF_PAIR[1]}"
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
    echo "⚠ /dev/kvm no disponible: la VM será muy lenta." >&2
    echo "  Kali/Debian: sudo usermod -aG kvm \$USER  (y vuelve a entrar)" >&2
    ARGS+=(-cpu max)
fi

# GL es necesario para que Hyprland arranque con aceleración.
# Backend alternativo: AURORA_QEMU_DISPLAY=sdl,gl=on ./scripts/run-qemu.sh
# Respaldo sin aceleración: AURORA_QEMU_SAFE=1 ./scripts/run-qemu.sh
if [[ "${AURORA_QEMU_SAFE:-0}" == "1" ]]; then
    ARGS+=(-vga std)
else
    ARGS+=(-device virtio-vga-gl -display "${AURORA_QEMU_DISPLAY:-gtk,gl=on}")
fi

echo "▸ Arrancando $ISO…"
qemu-system-x86_64 "${ARGS[@]}"

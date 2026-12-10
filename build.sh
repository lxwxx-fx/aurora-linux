#!/usr/bin/env bash
# ------------------------------------------------------------------
# Aurora Linux — construye la ISO con mkarchiso (requiere Arch Linux).
# Uso: sudo ./build.sh
# ------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")"

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    cat <<'EOF'
Uso: sudo ./build.sh

Requiere: archiso, ~20 GB libres, 8 GB RAM recomendados.
Salida:   out/aurora-linux-2026.1-x86_64.iso

Instala dependencias con: sudo ./scripts/bootstrap-host.sh
EOF
    exit 0
fi

if [[ $EUID -ne 0 ]]; then
    exec sudo bash "$0" "$@"
fi

if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "✗ Falta mkarchiso. Instala archiso:  sudo pacman -S archiso" >&2
    exit 1
fi

STAGE="archiso/airootfs/usr/share/aurora/install"
cleanup() { rm -rf "$STAGE"; }
trap cleanup EXIT

# En archivos copiados desde Windows los bits +x pueden perderse.
chmod +x archiso/airootfs/root/customize_airootfs.sh \
    archiso/airootfs/usr/local/bin/aurora-theme \
    archiso/airootfs/usr/local/bin/aurora-power \
    archiso/airootfs/etc/skel/.config/hypr/scripts/*.sh 2>/dev/null || true

echo "▸ Preparando bundle post-instalación dentro de la ISO…"
rm -rf "$STAGE"
mkdir -p "$STAGE/backgrounds" "$STAGE/share" "$STAGE/bin"
cp install.sh "$STAGE/"
cp archiso/packages.x86_64 "$STAGE/"
cp -a archiso/airootfs/etc/skel "$STAGE/skel"
cp -a archiso/airootfs/usr/share/backgrounds/aurora/. "$STAGE/backgrounds/"
tar -C archiso/airootfs/usr/share/aurora --exclude='./install' -cf - . \
    | tar -C "$STAGE/share" -xf -
cp archiso/airootfs/usr/local/bin/aurora-theme "$STAGE/bin/"
cp archiso/airootfs/usr/local/bin/aurora-power "$STAGE/bin/"
cp -a archiso/airootfs/usr/share/plymouth/themes/aurora "$STAGE/plymouth"
chmod +x "$STAGE/install.sh" "$STAGE/bin/aurora-theme" "$STAGE/bin/aurora-power" \
    "$STAGE/skel/.config/hypr/scripts/"*.sh

mkdir -p out
rm -rf work

echo "▸ mkarchiso: esto tarda entre 20 y 60 minutos…"
mkarchiso -v -w work -o out archiso

echo
echo "✓ ISO lista:"
ls -lh out/*.iso

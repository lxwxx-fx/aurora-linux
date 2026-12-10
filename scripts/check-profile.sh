#!/usr/bin/env bash
# Aurora Linux — comprobaciones estáticas del perfil
set -euo pipefail
cd "$(dirname "$0")/.."

FAIL=0
ok()  { printf '  ✓ %s\n' "$1"; }
bad() { printf '  ✗ %s\n' "$1"; FAIL=1; }

echo "▸ Archivos obligatorios"
for f in \
    archiso/profiledef.sh \
    archiso/packages.x86_64 \
    archiso/pacman.conf \
    archiso/grub/grub.cfg \
    archiso/syslinux/syslinux.cfg \
    archiso/airootfs/root/customize_airootfs.sh \
    archiso/airootfs/etc/skel/.config/hypr/hyprland.conf \
    archiso/airootfs/etc/skel/.config/waybar/config.jsonc \
    archiso/airootfs/etc/skel/.config/waybar/style.css \
    archiso/airootfs/usr/share/backgrounds/aurora/aurora-01.png \
    archiso/airootfs/usr/local/bin/aurora-theme \
    archiso/airootfs/usr/local/bin/aurora-power \
    archiso/airootfs/etc/plymouth/plymouthd.conf \
    archiso/airootfs/etc/mkinitcpio.conf.d/aurora-archiso.conf \
    archiso/airootfs/usr/share/plymouth/themes/aurora/aurora.plymouth \
    archiso/airootfs/usr/share/plymouth/themes/aurora/aurora.script \
    install.sh build.sh; do
    [[ -f "$f" ]] && ok "$f" || bad "falta $f"
done

echo "▸ Etiqueta de la ISO coherente"
LABEL="$(sed -n 's/^iso_label="\(.*\)"/\1/p' archiso/profiledef.sh)"
grep -q "archisolabel=$LABEL" archiso/grub/grub.cfg && ok "grub: $LABEL" || bad "grub no usa $LABEL"
grep -q "archisolabel=$LABEL" archiso/syslinux/syslinux.cfg && ok "syslinux: $LABEL" || bad "syslinux no usa $LABEL"

echo "▸ Initramfs y arranque"
PKGLIST="archiso/packages.x86_64"
for p in grub syslinux mkinitcpio mkinitcpio-archiso plymouth; do
    grep -qx "$p" "$PKGLIST" && ok "paquete $p" || bad "falta el paquete $p en packages.x86_64"
done
INITRAMFS="archiso/airootfs/etc/mkinitcpio.conf.d/aurora-archiso.conf"
for h in archiso memdisk plymouth microcode; do
    grep -qE "^HOOKS=.*[[:space:](]${h}[[:space:])]" "$INITRAMFS" \
        && ok "hook $h" || bad "falta el hook $h en $INITRAMFS"
done
if grep -q 'ucode.img' archiso/grub/grub.cfg archiso/syslinux/syslinux.cfg; then
    bad "grub/syslinux referencian ucode.img (el hook microcode lo embebe: el archivo no existe)"
else
    ok "microcódigo embebido en el initramfs"
fi

echo "▸ Sintaxis de shell"
while IFS= read -r -d '' f; do
    if bash -n "$f" 2>/dev/null; then ok "$f"; else bad "sintaxis en $f"; fi
done < <(find . -name '*.sh' -not -path './work/*' -not -path './out/*' -print0)

echo "▸ JSON válido"
while IFS= read -r -d '' f; do
    if command -v jq >/dev/null 2>&1; then
        if jq empty "$f" >/dev/null 2>&1; then ok "$f"; else bad "JSON inválido: $f"; fi
    fi
done < <(find archiso/airootfs -type f \( -name '*.json' -o -name '*.jsonc' -o -name 'layout' \) -print0)

echo "▸ Scripts ejecutables"
for f in build.sh install.sh scripts/run-qemu.sh scripts/make-usb.sh \
         scripts/build-docker.sh \
         archiso/airootfs/root/customize_airootfs.sh \
         archiso/airootfs/usr/local/bin/aurora-theme \
         archiso/airootfs/usr/local/bin/aurora-power \
         archiso/airootfs/etc/skel/.config/hypr/scripts/wallpaper.sh \
         archiso/airootfs/etc/skel/.config/hypr/scripts/keybinds.sh; do
    [[ -x "$f" ]] && ok "$f" || bad "sin permiso +x: $f (chmod +x)"
done

echo "▸ Paquetes que existen en Arch"
# Renombrados o de AUR que romperían el build de la ISO.
while read -r viejo nuevo; do
    if grep -qx "$viejo" archiso/packages.x86_64; then
        bad "'$viejo' no está en los repos oficiales; usa '$nuevo'"
    else
        ok "sin '$viejo' (correcto: $nuevo)"
    fi
done <<'EOF'
tuigreet greetd-tuigreet
rofi-wayland rofi
swww awww
p7zip 7zip
adw-gtk3 adw-gtk-theme
libva-mesa-driver mesa
wlogout aurora-power (rofi)
EOF

echo "▸ Temas intercambiables"
for f in \
    archiso/airootfs/etc/skel/.config/waybar/style.css \
    archiso/airootfs/etc/skel/.config/swaync/style.css; do
    begin=$(grep -c 'AURORA-THEME-BEGIN' "$f" || true)
    end=$(grep -c 'AURORA-THEME-END' "$f" || true)
    if [[ "$begin" == 1 && "$end" == 1 ]]; then
        ok "marcadores en $f"
    else
        bad "marcadores de tema desbalanceados en $f ($begin/$end)"
    fi
done
if grep -q 'THEMES=(borealis nocturne forest)' archiso/airootfs/usr/local/bin/aurora-theme; then
    ok "aurora-theme define los 3 temas"
else
    bad "aurora-theme no define la lista de temas esperada"
fi
if grep -qr 'splash' archiso/grub/grub.cfg archiso/syslinux/syslinux.cfg; then
    ok "parámetro splash en los gestores de arranque"
else
    bad "falta splash en GRUB/syslinux (Plymouth no se verá)"
fi

echo
if [[ "$FAIL" -eq 0 ]]; then
    echo "✓ Perfil correcto."
else
    echo "✗ Hay errores en el perfil." >&2
    exit 1
fi

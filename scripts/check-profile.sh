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
    archiso/airootfs/etc/hostname \
    archiso/airootfs/etc/locale.conf \
    archiso/airootfs/etc/vconsole.conf \
    archiso/airootfs/etc/greetd/config.toml \
    archiso/airootfs/etc/skel/.config/hypr/hyprland.lua \
    archiso/airootfs/etc/skel/.config/hypr/theme.lua \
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

echo "▸ Configuración regional de la ISO live"
ETC="archiso/airootfs/etc"
if [[ -L "$ETC/localtime" && "$(readlink "$ETC/localtime")" == "/usr/share/zoneinfo/America/Lima" ]]; then
    ok "localtime -> America/Lima"
else
    bad "etc/localtime no apunta a /usr/share/zoneinfo/America/Lima"
fi
grep -qx 'LANG=es_PE.UTF-8' "$ETC/locale.conf" \
    && ok "LANG=es_PE.UTF-8" \
    || bad "locale.conf no define LANG=es_PE.UTF-8"
grep -qx 'KEYMAP=la-latin1' "$ETC/vconsole.conf" \
    && ok "KEYMAP=la-latin1" \
    || bad "vconsole.conf no define KEYMAP=la-latin1"
grep -qx 'aurora' "$ETC/hostname" \
    && ok "hostname aurora" \
    || bad "hostname distinto de aurora"
grep -Fq 'es_PE\.UTF-8 UTF-8' archiso/airootfs/root/customize_airootfs.sh \
    && ok "customize habilita es_PE en locale.gen" \
    || bad "customize no habilita es_PE en locale.gen"
grep -q 'systemctl mask systemd-firstboot.service' archiso/airootfs/root/customize_airootfs.sh \
    && ok "systemd-firstboot enmascarado" \
    || bad "customize no enmascara systemd-firstboot"

echo "▸ Configuración de Hyprland en Lua"
HYPR_CFG="archiso/airootfs/etc/skel/.config/hypr/hyprland.lua"
THEME_CFG="archiso/airootfs/etc/skel/.config/hypr/theme.lua"
grep -q 'require("theme")' "$HYPR_CFG" && ok "hyprland.lua carga el módulo de tema" || bad "hyprland.lua no carga theme.lua"
grep -q 'hl\.config' "$HYPR_CFG" && ok "hyprland.lua usa hl.config" || bad "hyprland.lua no usa hl.config"
grep -q '^return {' "$THEME_CFG" && ok "theme.lua devuelve la paleta" || bad "theme.lua no devuelve una tabla"
if [[ -e archiso/airootfs/etc/skel/.config/hypr/hyprland.conf ]]; then
    bad "queda hyprland.conf (Hyprland 0.57 ya no lo lee)"
else
    ok "sin hyprland.conf legacy"
fi
if [[ -e archiso/airootfs/etc/skel/.config/hypr/theme.conf ]]; then
    bad "queda theme.conf legacy (migra a theme.lua)"
else
    ok "sin theme.conf legacy"
fi
grep -q 'hypr/theme\.lua' archiso/airootfs/usr/local/bin/aurora-theme \
    && ok "aurora-theme escribe theme.lua" || bad "aurora-theme no escribe hypr/theme.lua"
if grep -q 'hypr/theme\.conf' archiso/airootfs/usr/local/bin/aurora-theme; then
    bad "aurora-theme todavía referencia theme.conf"
else
    ok "aurora-theme sin referencias a theme.conf"
fi

echo "▸ Lanzamiento y paquetes del escritorio"
if grep -q '^command = "start-hyprland"' archiso/airootfs/etc/greetd/config.toml; then
    ok "greetd usa start-hyprland"
else
    bad "greetd no usa start-hyprland en command"
fi
if grep -q '^command = "Hyprland"' archiso/airootfs/etc/greetd/config.toml; then
    bad "greetd arranca Hyprland directamente (sin start-hyprland)"
else
    ok "greetd no arranca Hyprland directamente"
fi
PKGLIST="archiso/packages.x86_64"
for p in hyprpolkitagent xdg-desktop-portal-hyprland swaync; do
    grep -qx "$p" "$PKGLIST" && ok "paquete $p" || bad "falta el paquete $p en packages.x86_64"
done

echo "▸ Etiqueta de la ISO coherente"
LABEL="$(sed -n 's/^iso_label="\(.*\)"/\1/p' archiso/profiledef.sh)"
grep -q "archisolabel=$LABEL" archiso/grub/grub.cfg && ok "grub: $LABEL" || bad "grub no usa $LABEL"
grep -q "archisolabel=$LABEL" archiso/syslinux/syslinux.cfg && ok "syslinux: $LABEL" || bad "syslinux no usa $LABEL"

echo "▸ Opciones de QEMU"
QEMU="scripts/run-qemu.sh"
grep -qE '^[[:space:]]*-smp[[:space:]]+2([[:space:]]|$)' "$QEMU" \
    && ok "QEMU usa -smp 2" \
    || bad "run-qemu no usa -smp 2"
grep -q 'AURORA_QEMU_DISPLAY' "$QEMU" \
    && ok "run-qemu soporta AURORA_QEMU_DISPLAY" \
    || bad "run-qemu no soporta AURORA_QEMU_DISPLAY"
grep -q 'AURORA_QEMU_SAFE' "$QEMU" \
    && ok "run-qemu soporta AURORA_QEMU_SAFE" \
    || bad "run-qemu no soporta AURORA_QEMU_SAFE"
grep -q -- '-device virtio-vga-gl' "$QEMU" \
    && ok "run-qemu usa virtio-vga-gl" \
    || bad "run-qemu no usa virtio-vga-gl"
grep -qE -- '-vga[[:space:]]+std' "$QEMU" \
    && ok "run-qemu tiene respaldo -vga std" \
    || bad "run-qemu no tiene respaldo -vga std"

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

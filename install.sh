#!/usr/bin/env bash
# ------------------------------------------------------------------
# Aurora Linux — aplica el escritorio a un Arch Linux ya instalado.
#
# Uso (como root, o con sudo):
#   ./install.sh                       # usuario que invoca sudo
#   ./install.sh --user nombre         # otro usuario
#   ./install.sh --root /mnt --user X  # sistema instalado montado en /mnt
#
# Instala paquetes, dotfiles, fondos, el tema Plymouth y activa servicios.
# Los configs existentes se guardan en ~/.config/aurora-backup-<fecha>.
# ------------------------------------------------------------------
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BUNDLE_DIR="/usr/share/aurora/install"

usage() {
    cat <<'EOF'
Uso: sudo ./install.sh [--user USUARIO] [--root RUTA]

  --user USUARIO   usuario que recibirá el escritorio (por defecto: SUDO_USER)
  --root RUTA      aplica dentro de un sistema montado (p. ej. /mnt) vía arch-chroot

Ejemplos:
  sudo ./install.sh
  sudo ./install.sh --user ana
  sudo ./install.sh --root /mnt --user ana

EOF
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    usage
    exit 0
fi

# ── Origen de los recursos (árbol del proyecto o bundle de la ISO) ──
if [[ -d "$SCRIPT_DIR/archiso/airootfs/etc/skel" ]]; then
    SKEL="$SCRIPT_DIR/archiso/airootfs/etc/skel"
    PKGLIST="$SCRIPT_DIR/archiso/packages.x86_64"
    BG_SRC="$SCRIPT_DIR/archiso/airootfs/usr/share/backgrounds/aurora"
    SHARE_SRC="$SCRIPT_DIR/archiso/airootfs/usr/share/aurora"
    AURORA_THEME_SRC="$SCRIPT_DIR/archiso/airootfs/usr/local/bin/aurora-theme"
    AURORA_POWER_SRC="$SCRIPT_DIR/archiso/airootfs/usr/local/bin/aurora-power"
    PLYMOUTH_SRC="$SCRIPT_DIR/archiso/airootfs/usr/share/plymouth/themes/aurora"
elif [[ -d "$BUNDLE_DIR/skel" ]]; then
    SKEL="$BUNDLE_DIR/skel"
    PKGLIST="$BUNDLE_DIR/packages.x86_64"
    BG_SRC="$BUNDLE_DIR/backgrounds"
    SHARE_SRC="$BUNDLE_DIR/share"
    AURORA_THEME_SRC="$BUNDLE_DIR/bin/aurora-theme"
    AURORA_POWER_SRC="$BUNDLE_DIR/bin/aurora-power"
    PLYMOUTH_SRC="$BUNDLE_DIR/plymouth"
else
    echo "✗ No encuentro los archivos de Aurora (skel, packages.x86_64)." >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    exec sudo bash "$0" "$@"
fi

TARGET_USER=""
ROOT_TARGET=""
while (($#)); do
    case "$1" in
        --user)
            TARGET_USER="${2:-}"
            shift 2
            ;;
        --root)
            ROOT_TARGET="${2:-}"
            shift 2
            ;;
        *)
            echo "Opción desconocida: $1 (usa --help)" >&2
            exit 1
            ;;
    esac
done

STAMP="$(date +%Y%m%d-%H%M%S)"

# ── Modo offline: aplicar dentro de un sistema montado en /mnt ──
if [[ -n "$ROOT_TARGET" ]]; then
    [[ -d "$ROOT_TARGET/etc" ]] || {
        echo "✗ $ROOT_TARGET no parece un sistema instalado (falta /etc)." >&2
        exit 1
    }
    command -v arch-chroot >/dev/null 2>&1 || {
        echo "✗ Falta arch-chroot (paquete arch-install-scripts)." >&2
        exit 1
    }

    if [[ -z "$TARGET_USER" ]]; then
        # En el live, SUDO_USER es "aurora" y no existe en el sistema destino.
        candidates="$(find "$ROOT_TARGET/home" -mindepth 1 -maxdepth 1 -type d \
            -printf '%f ' 2>/dev/null || true)"
        prompt="Usuario de escritorio en el sistema destino"
        [[ -n "$candidates" ]] && prompt+=" [$candidates]"
        read -rp "$prompt: " TARGET_USER
    fi

    DEST="$ROOT_TARGET/usr/share/aurora/install"
    echo "▸ Preparando bundle en $DEST…"
    install -d "$DEST/backgrounds" "$DEST/share" "$DEST/bin"
    rm -rf "$DEST/skel" "$DEST/plymouth"
    cp -a "$SKEL" "$DEST/skel"
    cp "$PKGLIST" "$DEST/packages.x86_64"
    cp -a "$BG_SRC/." "$DEST/backgrounds/"
    cp -a "$SHARE_SRC/." "$DEST/share/"
    if [[ -n "$AURORA_THEME_SRC" && -f "$AURORA_THEME_SRC" ]]; then
        cp "$AURORA_THEME_SRC" "$DEST/bin/aurora-theme"
        chmod +x "$DEST/bin/aurora-theme"
    fi
    if [[ -n "$AURORA_POWER_SRC" && -f "$AURORA_POWER_SRC" ]]; then
        cp "$AURORA_POWER_SRC" "$DEST/bin/aurora-power"
        chmod +x "$DEST/bin/aurora-power"
    fi
    if [[ -n "$PLYMOUTH_SRC" && -d "$PLYMOUTH_SRC" ]]; then
        cp -a "$PLYMOUTH_SRC" "$DEST/plymouth"
    fi
    if [[ -f "$SCRIPT_DIR/install.sh" ]]; then
        cp "$SCRIPT_DIR/install.sh" "$DEST/install.sh"
    else
        cp "$0" "$DEST/install.sh"
    fi
    chmod +x "$DEST/install.sh" "$DEST/skel/.config/hypr/scripts/"*.sh 2>/dev/null || true

    # DNS temporal para que pacman descargue dentro del chroot.
    if [[ ! -s "$ROOT_TARGET/etc/resolv.conf" ]]; then
        cp -L /etc/resolv.conf "$ROOT_TARGET/etc/resolv.conf" 2>/dev/null || true
    fi

    echo "▸ Aplicando Aurora dentro de $ROOT_TARGET…"
    arch-chroot "$ROOT_TARGET" /usr/share/aurora/install/install.sh --user "$TARGET_USER"
    exit $?
fi

TARGET_USER="${TARGET_USER:-${SUDO_USER:-}}"
if [[ -z "$TARGET_USER" ]]; then
    read -rp "Usuario de escritorio: " TARGET_USER
fi
if ! id "$TARGET_USER" >/dev/null 2>&1; then
    echo "✗ El usuario '$TARGET_USER' no existe." >&2
    exit 1
fi
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
if [[ -z "$USER_HOME" || "$USER_HOME" == "/" ]]; then
    echo "✗ Home inválido para '$TARGET_USER'." >&2
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    echo "✗ Aurora necesita pacman (Arch Linux o derivado)." >&2
    exit 1
fi

echo "▸ Instalando paquetes del escritorio (esto puede tardar)…"
mapfile -t ALL_PKGS < <(grep -vE '^[[:space:]]*(#|$)' "$PKGLIST" | awk '{print $1}')

LIVE_ONLY=(base linux linux-firmware intel-ucode amd-ucode mkinitcpio \
    mkinitcpio-archiso grub syslinux efibootmgr dosfstools e2fsprogs \
    exfatprogs ntfs-3g archinstall reflector systemd systemd-sysvcompat)
is_live_only() {
    local p="$1" x
    for x in "${LIVE_ONLY[@]}"; do
        [[ "$p" == "$x" ]] && return 0
    done
    return 1
}

PKGS=()
for p in "${ALL_PKGS[@]}"; do
    is_live_only "$p" || PKGS+=("$p")
done
if ((${#PKGS[@]})); then
    pacman -S --needed --noconfirm "${PKGS[@]}"
fi

echo "▸ Instalando el selector de temas…"
if [[ -n "$AURORA_THEME_SRC" && -f "$AURORA_THEME_SRC" ]]; then
    install -Dm755 "$AURORA_THEME_SRC" /usr/local/bin/aurora-theme
else
    echo "  ⚠ No encontré aurora-theme; se omite."
fi

echo "▸ Instalando el menú de energía…"
if [[ -n "$AURORA_POWER_SRC" && -f "$AURORA_POWER_SRC" ]]; then
    install -Dm755 "$AURORA_POWER_SRC" /usr/local/bin/aurora-power
else
    echo "  ⚠ No encontré aurora-power; se omite."
fi

echo "▸ Respaldando configuraciones existentes…"
BACKUP="$USER_HOME/.config/aurora-backup-$STAMP"
for d in hypr waybar kitty rofi swaync wlogout cava fastfetch gtk-3.0 gtk-4.0; do
    if [[ -e "$USER_HOME/.config/$d" ]]; then
        mkdir -p "$BACKUP"
        mv "$USER_HOME/.config/$d" "$BACKUP/"
    fi
done
for f in .bashrc .bash_profile; do
    if [[ -e "$USER_HOME/$f" ]]; then
        mkdir -p "$BACKUP"
        cp -a "$USER_HOME/$f" "$BACKUP/"
    fi
done

echo "▸ Copiando dotfiles de Aurora…"
chmod +x "$SKEL/.config/hypr/scripts/"*.sh 2>/dev/null || true
mkdir -p "$USER_HOME/.config"
cp -a "$SKEL/.config/." "$USER_HOME/.config/"
cp -a "$SKEL/.bashrc" "$SKEL/.bash_profile" "$USER_HOME/"
chown -R "$TARGET_USER:$(id -gn "$TARGET_USER")" \
    "$USER_HOME/.config" "$USER_HOME/.bashrc" "$USER_HOME/.bash_profile"

# Nuevos usuarios heredan el tema.
cp -a "$SKEL/." /etc/skel/

echo "▸ Instalando fondos y recursos del sistema…"
install -d /usr/share/backgrounds/aurora /usr/share/aurora
cp -f "$BG_SRC"/*.png /usr/share/backgrounds/aurora/
if [[ -d "$SHARE_SRC" ]]; then
    cp -f "$SHARE_SRC"/* /usr/share/aurora/ 2>/dev/null || true
fi

# ── Plymouth ────────────────────────────────────────────────────
configure_plymouth() {
    if ! command -v plymouth-set-default-theme >/dev/null 2>&1; then
        echo "  ⚠ Plymouth no está instalado; se omite el splash de arranque."
        return 0
    fi

    install -d /usr/share/plymouth/themes/aurora
    if [[ -n "$PLYMOUTH_SRC" && -d "$PLYMOUTH_SRC" ]]; then
        cp -f "$PLYMOUTH_SRC"/aurora.plymouth "$PLYMOUTH_SRC"/aurora.script \
            /usr/share/plymouth/themes/aurora/ 2>/dev/null || true
        cp -f "$PLYMOUTH_SRC"/*.png /usr/share/plymouth/themes/aurora/ 2>/dev/null || true
    fi

    install -d /etc/plymouth
    cat > /etc/plymouth/plymouthd.conf <<'EOF'
[Daemon]
Theme=aurora
ShowDelay=0
DeviceTimeout=8
EOF

    local mk=/etc/mkinitcpio.conf
    if [[ -f "$mk" ]]; then
        cp -a "$mk" "$mk.aurora-$STAMP"
        if ! grep -qE '^HOOKS=.*plymouth' "$mk"; then
            if grep -qE '^HOOKS=.*autodetect' "$mk"; then
                sed -i -E 's/^HOOKS=\((.*)autodetect/HOOKS=(\1plymouth autodetect/' "$mk"
            elif grep -qE '^HOOKS=.*udev' "$mk"; then
                sed -i -E 's/^HOOKS=\(([^)]*[[:space:]])udev([[:space:]])/HOOKS=(\1udev\2plymouth /' "$mk"
            else
                sed -i -E 's/^HOOKS=\(/HOOKS=(plymouth /' "$mk"
            fi
        fi
        grep -qE '^PLYMOUTH_THEMES=' "$mk" || printf '\nPLYMOUTH_THEMES=(aurora)\n' >> "$mk"
    fi

    if ! plymouth-set-default-theme -R aurora; then
        echo "  ⚠ No pude regenerar el initramfs con plymouth-set-default-theme."
        mkinitcpio -P || true
    fi

    if [[ -f /etc/default/grub ]]; then
        cp -a /etc/default/grub "/etc/default/grub.aurora-$STAMP"
        if ! grep -qE '^GRUB_CMDLINE_LINUX_DEFAULT=.*\bsplash\b' /etc/default/grub; then
            if grep -q '^GRUB_CMDLINE_LINUX_DEFAULT=""' /etc/default/grub; then
                sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=""$/GRUB_CMDLINE_LINUX_DEFAULT="splash"/' /etc/default/grub
            else
                sed -i -E 's/^(GRUB_CMDLINE_LINUX_DEFAULT="[^"]*)"/\1 splash"/' /etc/default/grub
            fi
        fi
        if command -v grub-mkconfig >/dev/null 2>&1 && [[ -f /boot/grub/grub.cfg ]]; then
            grub-mkconfig -o /boot/grub/grub.cfg >/dev/null
        fi
    fi
}

echo "▸ Configurando Plymouth (splash de arranque)…"
configure_plymouth

echo "▸ Configurando greetd…"
install -d /etc/greetd
cat > /etc/greetd/config.toml <<'EOF'
[terminal]
vt = 2

[default_session]
command = "tuigreet --time --remember --remember-user-session --asterisks --greeting 'Aurora Linux · Borealis' --cmd start-hyprland"
user = "greeter"
EOF
if ! id greeter >/dev/null 2>&1; then
    useradd -r -M -d /var/cache/greetd -s /usr/bin/nologin greeter
fi

echo "▸ Activando servicios…"
systemctl set-default graphical.target
systemctl enable greetd.service NetworkManager.service bluetooth.service
systemctl --global enable pipewire.service pipewire-pulse.service wireplumber.service
systemctl mask getty@tty2.service >/dev/null 2>&1 || true

echo "▸ Añadiendo '$TARGET_USER' a grupos de hardware…"
for grp in wheel video audio input storage network rfkill; do
    if getent group "$grp" >/dev/null; then
        usermod -aG "$grp" "$TARGET_USER"
    fi
done

echo
echo "✓ Aurora Linux aplicado a '$TARGET_USER'."
echo "  · Reinicia y entra por greetd (tuigreet) para iniciar Hyprland."
echo "  · Atajos: Súper + A (ayuda) · Súper + T (cambiar tema) · Súper + W (fondo)."
echo "  · Backups: $BACKUP"
echo "  · Teclado: edita kb_layout en ~/.config/hypr/hyprland.lua (latam por defecto)."

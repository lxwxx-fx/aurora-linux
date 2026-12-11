#!/usr/bin/env bash
# ------------------------------------------------------------------
# Aurora Linux — preparación del sistema live
# Ejecutado por mkarchiso dentro del airootfs.
# ------------------------------------------------------------------
set -euo pipefail

echo "[aurora] Configurando locale…"
sed -i 's/^#\s*\(en_US\.UTF-8 UTF-8\)/\1/' /etc/locale.gen
sed -i 's/^#\s*\(es_PE\.UTF-8 UTF-8\)/\1/' /etc/locale.gen
locale-gen

echo "[aurora] Creando usuario live…"
if ! id aurora &>/dev/null; then
    useradd -m -G wheel,video,audio,input,storage,network,rfkill -s /bin/bash aurora
fi
echo 'aurora:aurora' | chpasswd
echo 'root:aurora' | chpasswd

install -dm 755 /etc/sudoers.d
printf '%%wheel ALL=(ALL:ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/10-aurora
chmod 440 /etc/sudoers.d/10-aurora

echo "[aurora] Instalando dotfiles en /home/aurora…"
cp -a /etc/skel/. /home/aurora/
chown -R aurora:aurora /home/aurora

su - aurora -c 'xdg-user-dirs-update' >/dev/null 2>&1 || true

echo "[aurora] Habilitando servicios…"
systemctl enable NetworkManager.service
systemctl enable bluetooth.service
systemctl enable greetd.service
systemctl enable systemd-timesyncd.service
systemctl --global enable pipewire.service pipewire-pulse.service wireplumber.service

systemctl set-default graphical.target

# Evita el "Initial Setup" de systemd en la ISO live.
systemctl mask systemd-firstboot.service

# greetd ocupa la VT 2: evitamos que getty luche por ella.
systemctl mask getty@tty2.service

echo "[aurora] Configurando Plymouth…"
plymouth-set-default-theme aurora
mkinitcpio -P

echo "[aurora] Listo."

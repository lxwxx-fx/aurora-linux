#!/usr/bin/env bash
# ------------------------------------------------------------------
# Aurora Linux — perfil archiso
# ------------------------------------------------------------------
# shellcheck disable=SC2034

iso_name="aurora-linux"
iso_label="AURORA_2026"
iso_publisher="Aurora Linux Project"
iso_application="Aurora Linux — Live ISO (Hyprland)"
iso_version="2026.1"
install_dir="arch"
buildmodes=('iso')
bootmodes=('bios.syslinux' 'uefi.grub')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/customize_airootfs.sh"]="0:0:755"
  ["/etc/skel/.config/hypr/scripts/wallpaper.sh"]="0:0:755"
  ["/etc/skel/.config/hypr/scripts/keybinds.sh"]="0:0:755"
  ["/usr/local/bin/aurora-theme"]="0:0:755"
  ["/usr/local/bin/aurora-power"]="0:0:755"
)

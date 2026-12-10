#!/usr/bin/env bash
# Aurora Linux — instala dependencias de desarrollo en Arch
set -euo pipefail
if [[ $EUID -ne 0 ]]; then exec sudo bash "$0" "$@"; fi

pacman -Syu --needed --noconfirm \
    archiso \
    arch-install-scripts \
    dosfstools \
    mtools \
    libisoburn \
    squashfs-tools \
    grub \
    qemu-full \
    edk2-ovmf \
    shellcheck \
    jq

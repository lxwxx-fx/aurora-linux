#!/usr/bin/env bash
# ------------------------------------------------------------------
# Aurora Linux — construye la ISO dentro de un contenedor Arch.
#
# Pensado para Kali, Debian, Ubuntu, Fedora… cualquier host con Docker
# o Podman. No necesitas archiso ni pacman en el host.
#
# Uso:
#   ./scripts/build-docker.sh
#   IMAGE=archlinux:latest ./scripts/build-docker.sh
#   CONTAINER_ENGINE=podman ./scripts/build-docker.sh
# ------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")/.."

ENGINE="${CONTAINER_ENGINE:-}"
if [[ -z "$ENGINE" ]]; then
    for c in docker podman; do
        if command -v "$c" >/dev/null 2>&1; then
            ENGINE="$c"
            break
        fi
    done
fi
if [[ -z "$ENGINE" ]]; then
    echo "✗ No encuentro docker ni podman." >&2
    echo "  Kali/Debian:  sudo apt install -y docker.io && sudo systemctl enable --now docker" >&2
    exit 1
fi

IMAGE="${IMAGE:-archlinux:latest}"

# Si el motor no responde sin privilegios, se usa sudo.
PREFIX=()
if ! "$ENGINE" info >/dev/null 2>&1; then
    PREFIX=(sudo)
fi

VOLUME="$PWD:/profile"
[[ "$ENGINE" == "podman" ]] && VOLUME="$PWD:/profile:z"

if ! "${PREFIX[@]}" "$ENGINE" info >/dev/null 2>&1; then
    echo "✗ $ENGINE no responde." >&2
    echo "  Kali/Debian: sudo systemctl enable --now docker" >&2
    echo "  Y añade tu usuario al grupo: sudo usermod -aG docker \$USER" >&2
    exit 1
fi

echo "▸ Motor: $ENGINE · Imagen: $IMAGE · Perfil: archiso/"
echo "▸ Esto descarga paquetes y tarda entre 20 y 60 minutos…"
echo

"${PREFIX[@]}" "$ENGINE" run --rm -it --privileged \
    -e HOST_UID="$(id -u)" \
    -e HOST_GID="$(id -g)" \
    -v "$VOLUME" \
    -w /profile \
    "$IMAGE" bash -lc '
        set -euo pipefail

        # La imagen oficial ya trae el llavero: solo hay que actualizarlo.
        pacman -Syu --noconfirm --needed archlinux-keyring

        # OJO: grub es "optdepends" de archiso. Sin él, mkarchiso no puede
        # generar el arranque UEFI y el build falla.
        pacman -S --noconfirm --needed archiso grub

        # build.sh incluye el bundle post-instalación en la ISO.
        ./build.sh

        # El contenedor escribe como root: devolvemos los archivos al usuario.
        chown -R "${HOST_UID:-0}:${HOST_GID:-0}" out work 2>/dev/null || true
    '

echo
echo "✓ Listo. ISO en: out/"
ls -lh out/*.iso 2>/dev/null || true
echo
echo "  Pruébala con: ./scripts/run-qemu.sh"

SHELL := /bin/bash
ISO   := out/aurora-linux-2026.1-x86_64.iso

.PHONY: all build docker clean run run-bios usb check bootstrap install help

all: build

build:          ## Construye la ISO (Arch, root)
	sudo ./build.sh

docker:         ## Construye la ISO en un contenedor Arch (Kali/Debian/…)
	./scripts/build-docker.sh

run:            ## Prueba la ISO en QEMU (UEFI + GL)
	./scripts/run-qemu.sh

run-bios:       ## Prueba la ISO en QEMU (BIOS)
	./scripts/run-qemu.sh --bios

usb:            ## Graba a USB: make usb DEVICE=/dev/sdX
	@test -n "$(DEVICE)" || { echo "Uso: make usb DEVICE=/dev/sdX"; exit 1; }
	sudo ./scripts/make-usb.sh --device $(DEVICE)

check:          ## Comprobaciones estáticas del perfil
	./scripts/check-profile.sh

bootstrap:      ## Instala archiso, qemu y utilidades (Arch)
	sudo ./scripts/bootstrap-host.sh

install:        ## Aplica Aurora a un Arch ya instalado
	sudo ./install.sh

clean:          ## Borra artefactos de compilación
	rm -rf work out archiso/airootfs/usr/share/aurora/install

help:
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-12s %s\n", $$1, $$2}'

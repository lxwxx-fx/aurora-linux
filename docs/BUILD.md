# Compilar Aurora Linux

## Requisitos

| Recurso | Mínimo |
|---|---|
| SO | Arch Linux (o contenedor `archlinux:latest`) |
| Disco | 20 GB libres |
| RAM | 4 GB (8 GB recomendado) |
| Red | para descargar paquetes y firmas |
| Paquetes | `archiso`, `mtools`, `dosfstools`, `libisoburn`, `squashfs-tools`, `grub` |

```bash
sudo pacman -Syu --needed archiso arch-install-scripts dosfstools mtools \
  libisoburn squashfs-tools grub qemu-full edk2-ovmf shellcheck jq
# o:
sudo ./scripts/bootstrap-host.sh
```

## Compilación

Si el proyecto llegó desde Windows (zip/USB), restaura primero los permisos:

```bash
chmod +x build.sh install.sh scripts/*.sh \
  archiso/airootfs/root/customize_airootfs.sh \
  archiso/airootfs/usr/local/bin/aurora-theme \
  archiso/airootfs/etc/skel/.config/hypr/scripts/*.sh
```

```bash
sudo ./build.sh
```

El script:

1. Prepara el bundle post-instalación en `archiso/airootfs/usr/share/aurora/install/`
   (dotfiles, fondos, `aurora-theme` y el tema Plymouth).
2. Ejecuta `mkarchiso -v -w work -o out archiso`.
3. Deja la ISO en `out/aurora-linux-2026.1-x86_64.iso`.

### Plymouth

El splash de arranque se construye dentro de la ISO:

* Tema en `archiso/airootfs/usr/share/plymouth/themes/aurora/`.
* `archiso/airootfs/etc/mkinitcpio.conf.d/aurora-archiso.conf` define los
  hooks de archiso (`archiso`, `memdisk`…) **y** `plymouth`, además de
  `PLYMOUTH_THEMES=(aurora)`.
* `customize_airootfs.sh` ejecuta `plymouth-set-default-theme aurora` y
  regenera el initramfs.
* GRUB y syslinux arrancan con `quiet splash`; el microcódigo va embebido
  en el initramfs (hook `microcode`), por eso no se listan los `*-ucode.img`.

> No crees un `airootfs/etc/mkinitcpio.conf` completo: archiso copia el
> airootfs antes de instalar paquetes y el paquete `mkinitcpio` lo
> sobrescribiría. Usa siempre un drop-in en `mkinitcpio.conf.d/`.

Si cambias los PNG del tema (`branding/generate-plymouth.ps1`), vuelve a
copiarlos antes de compilar:

```bash
cp branding/plymouth/*.png archiso/airootfs/usr/share/plymouth/themes/aurora/
```

Opciones útiles de `mkarchiso`:

```bash
sudo mkarchiso -v -w work -o out archiso        # completo
sudo mkarchiso -v -w work -o out -r archiso     # reutiliza el airootfs
```

## Probar en QEMU

```bash
./scripts/run-qemu.sh          # UEFI + virtio GL
./scripts/run-qemu.sh --bios   # BIOS legacy
```

Hyprland necesita GL. Si la VM no arranca la sesión gráfica, revisa:

* `qemu-full` instalado (incluye virglrenderer).
* `/dev/kvm` disponible (`ls -l /dev/kvm`). Sin KVM va muy lento.
* Prueba `-display gtk,gl=on` (ya incluido) y GPU virtual `virtio-vga-gl`.

## Grabar USB

```bash
lsblk -dpno NAME,SIZE,MODEL
sudo ./scripts/make-usb.sh --device /dev/sdX
```

El script rechaza discos montados, el disco raíz y exige escribir `BORRAR`.

## Problemas comunes

| Síntoma | Causa / solución |
|---|---|
| `mkarchiso: command not found` | `sudo pacman -S archiso` |
| Error de firmas GPG | `sudo pacman -Sy archlinux-keyring` y reintenta |
| «No space left on device» | Limpia `work/`, `out/` y caché (`/var/cache/pacman/pkg`) |
| Paquete no encontrado | Actualiza el sistema antes (`pacman -Syu`); el perfil usa repos `core`/`extra` |
| La ISO no arranca en UEFI | Verifica que el USB se grabó en modo DD (no Rufus ISO-mode) |
| Hyprland falla en VM | Falta GL; usa virtio-gl o hardware real |

### WSL2

Puedes compilar dentro de WSL2 (Ubuntu → instala una distro Arch con `wsl --install -d archlinux` y ejecuta `sudo pacman -Sy archiso`). No podrás pasar el USB a WSL2: compila la ISO, cópiala a Windows y grábala con Rufus/balenaEtcher en modo DD.

### Docker

```bash
docker run --rm --privileged -v "$PWD:/work" -w /work archlinux:latest \
  bash -c "pacman -Sy --noconfirm archiso && ./build.sh"
```

## Cache y velocidad

* `ParallelDownloads = 10` ya está en `archiso/pacman.conf`.
* Para builds repetidos, conserva `work/` y usa `-r`.
* La compresión es `xz + bcj x86` (equilibrio tamaño/velocidad). Para builds rápidos de prueba puedes cambiar `airootfs_image_tool_options` a `zstd`.

## Verificación estática

```bash
./scripts/check-profile.sh
```

Comprueba archivos obligatorios, coherencia de `archisolabel`, sintaxis de scripts, JSON válido y permisos ejecutables.

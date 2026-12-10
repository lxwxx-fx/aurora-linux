# Changelog

Todas las fechas en formato ISO. Formato basado en Keep a Changelog.

## [2026.1] — 2026-12-10 · «Borealis»

### Añadido
- Perfil `archiso` completo para x86_64 con arranque UEFI (GRUB) y BIOS (syslinux).
- Tema GRUB con fondo Aurora y menú coloreado.
- Escritorio Hyprland con blur, sombras, esquinas redondeadas, borde animado y transiciones.
- Waybar con blur, workspaces en píldora y visualizador cava.
- Rofi, Kitty, SwayNC, Hyprlock, cava, fastfetch con paleta Aurora.
- Tres wallpapers originales y rotación animada con `swww`/`awww`.
- Usuario live `aurora` con autologin mediante greetd.
- `install.sh` para aplicar Aurora a un Arch instalado (paquetes, dotfiles, greetd/tuigreet).
- Scripts de build, prueba en QEMU, grabación USB y verificación estática.
- Documentación en español: build, instalación, diseño, personalización y roadmap.
- **Plymouth** con tema propio (`aurora`): fondo polar, logo orbital y progreso de puntos.
- **Selector de temas** `aurora-theme` con tres paletas (Borealis, Nocturne, Forest),
  atajo `Súper + T` e integración en Waybar, Rofi, Kitty, SwayNC y Hyprlock.
- `aurora-theme` reescribe solo bloques marcados (`AURORA-THEME-BEGIN/END`) y recarga
  Waybar/Hyprland en caliente.
- Menú de aplicaciones con acceso directo **Instalar Aurora Linux** (`archinstall`).
- Integración continua con ShellCheck + `check-profile.sh` y guía `CONTRIBUTING.md`.
- `scripts/build-docker.sh`: compila la ISO desde Kali, Debian, Ubuntu o Fedora
  usando un contenedor Arch (sin `pacman` en el host).
- `aurora-power`: menú de energía con Rofi (bloquear, salir, suspender, reiniciar, apagar).

### Cambiado
- Nombres de paquetes alineados con Arch 2026: `greetd-tuigreet`, `rofi`, `awww`,
  `7zip`, `adw-gtk-theme`; `libva-mesa-driver` ya viene en `mesa`.
- `wlogout` (solo AUR) sustituido por `aurora-power`; el perfil usa únicamente
  repos oficiales `core`/`extra`.
- `wallpaper.sh` detecta `swww` o `awww` automáticamente.
- `run-qemu.sh` encuentra OVMF tanto en Arch (`/usr/share/edk2*`) como en
  Debian/Kali (`/usr/share/OVMF`) y avisa de `kvm`/paquetes que faltan.

### Corregido
- La ISO no habría arrancado: `airootfs/etc/mkinitcpio.conf` se sobrescribía al
  instalar `mkinitcpio`. Ahora es un drop-in en `mkinitcpio.conf.d/` con los
  hooks `archiso`, `memdisk`, `plymouth` y `microcode`.
- Faltaban `mkinitcpio-archiso` y `syslinux` en `packages.x86_64`.
- GRUB/syslinux cargaban `*-ucode.img`, que `mkarchiso` no copia (el microcódigo
  va embebido): ahora solo se carga `initramfs-linux.img`.
- Faltaba `archiso/syslinux/splash.png` y la ruta de `MENU BACKGROUND`.

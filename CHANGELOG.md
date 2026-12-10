# Changelog

Todas las fechas en formato ISO. Formato basado en Keep a Changelog.

## [2026.1] — 2026-12-10 · «Borealis»

### Añadido
- Perfil `archiso` completo para x86_64 con arranque UEFI (GRUB) y BIOS (syslinux).
- Tema GRUB con fondo Aurora y menú coloreado.
- Escritorio Hyprland con blur, sombras, esquinas redondeadas, borde animado y transiciones.
- Waybar con blur, workspaces en píldora y visualizador cava.
- Rofi, Kitty, SwayNC, Hyprlock, wlogout, cava, fastfetch con paleta Aurora.
- Tres wallpapers originales y rotación animada con swww.
- Usuario live `aurora` con autologin mediante greetd.
- `install.sh` para aplicar Aurora a un Arch instalado (paquetes, dotfiles, greetd/tuigreet).
- Scripts de build, prueba en QEMU, grabación USB y verificación estática.
- Documentación en español: build, instalación, diseño, personalización y roadmap.
- **Plymouth** con tema propio (`aurora`): fondo polar, logo orbital y progreso de puntos.
- **Selector de temas** `aurora-theme` con tres paletas (Borealis, Nocturne, Forest),
  atajo `Súper + T` e integración en Waybar, Rofi, Kitty, SwayNC, Hyprlock y wlogout.
- `aurora-theme` reescribe solo bloques marcados (`AURORA-THEME-BEGIN/END`) y recarga
  Waybar/Hyprland en caliente.
- Menú de aplicaciones con acceso directo **Instalar Aurora Linux** (`archinstall`).
- Integración continua con ShellCheck + `check-profile.sh` y guía `CONTRIBUTING.md`.

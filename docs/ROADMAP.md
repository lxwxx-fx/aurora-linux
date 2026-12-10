# Roadmap

## v0.1 «Borealis» — actual

- [x] Perfil archiso (UEFI GRUB + BIOS syslinux) con branding
- [x] Hyprland con blur, sombras, bordes animados y animaciones de ventanas/workspaces
- [x] Waybar + cava, Rofi, Kitty, SwayNC, Hyprlock, menú de energía con Rofi
- [x] 3 wallpapers originales y rotación animada (`awww`, antiguo `swww`)
- [x] Usuario live `aurora`, autologin vía greetd
- [x] Post-instalación `install.sh` (paquetes + dotfiles + greetd/tuigreet)
- [x] Docs en español y verificador estático

## v0.2 «Polaris» — actual

- [x] **Plymouth** con logo y fondo Aurora (splash sin texto)
- [x] Selector de temas: 3 variantes (Borealis, Nocturne, Forest) con un solo comando
- [x] Compilación desde cualquier distro con Docker/Podman (`scripts/build-docker.sh`)
- [x] CI con ShellCheck + verificación del perfil
- [ ] **aurora-welcome**: bienvenida GTK (drivers, idioma, temas, enlaces)
- [ ] Wallpapers animados (WEBP/GIF) y transiciones programadas
- [ ] Presets de Waybar (compacta / extendida)
- [ ] ISO auto-construida en CI (GitHub Actions con contenedor Arch)
- [ ] Checksum SHA256 + firma en `out/`

## v0.3 «Aurora Core»

- [ ] Instalador gráfico **Calamares** con branding (o wrapper de archinstall)
- [ ] Repo propio `[aurora]` para paquetes de marca (welcome, temas, iconos)
- [ ] Perfil de hardware: detección NVIDIA/Intel/AMD y configuración automática
- [ ] Soporte Secure Boot (shim + MOK)
- [ ] ZRAM y tuned por defecto en live
- [ ] Traducciones EN/ES de la UI y docs

## v1.0

- [ ] Instalador probado en ≥10 equipos reales
- [ ] Actualizaciones reproducibles y snapshots (btrfs + snapper) opcionales
- [ ] Web con capturas, descarga y guía de instalación
- [ ] Gobernanza y plantillas de contribución

## Ideas abiertas

- Blur reactivo a la música (cava → shader/overlay).
- Barra de progreso de compilación en la ISO.
- Modo «focus» (oculta barra/notificaciones con una tecla).
- Fondo generativo diario según hora y estación.

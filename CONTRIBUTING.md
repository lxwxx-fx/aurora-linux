# Contribuir a Aurora Linux

¡Gracias por querer mejorar Aurora! Este documento resume cómo trabajar en el
proyecto sin romper el perfil de `mkarchiso`.

## Requisitos

* Arch Linux (VM o hardware) para compilar y probar.
* `git`, `shellcheck` y `jq` para las validaciones.
* `archiso` para generar la ISO: `sudo pacman -S archiso`.

## Flujo de trabajo

```bash
git clone <tu-fork> aurora-linux
cd aurora-linux

./scripts/check-profile.sh      # validaciones estáticas
sudo ./build.sh                 # ISO en out/
./scripts/run-qemu.sh           # prueba en QEMU
```

Antes de abrir un pull request:

1. `./scripts/check-profile.sh` debe terminar en verde.
2. `shellcheck -S warning build.sh install.sh scripts/*.sh` sin avisos.
3. Si tocaste Hyprland/Waybar/Rofi, pruébalo en la ISO (`run-qemu.sh`).
4. Si tocaste Plymouth, verifica que el splash aparece al arrancar.

## Estilo

* **Shell:** `bash` con `set -euo pipefail`, comillas dobles en variables,
  `local` en funciones y mensajes en español.
* **Finales de línea:** LF. `.gitattributes` lo fuerza; no lo cambies.
* **Configs:** comentarios en español, indentación de 4 espacios en shell y
  2 en JSON/CSS.
* **Colores:** usa siempre la paleta de `docs/DESIGN.md` o los marcadores
  `AURORA-THEME-BEGIN/END`, nunca hexadecimales sueltos en los dotfiles.

## Estructura

| Ruta | Qué contiene |
|---|---|
| `archiso/` | perfil `mkarchiso`, paquetes, menús de arranque |
| `archiso/airootfs/etc/skel/` | dotfiles canónicos (se copian al instalar) |
| `archiso/airootfs/usr/local/bin/aurora-theme` | selector de temas |
| `archiso/airootfs/usr/share/plymouth/themes/aurora/` | tema de arranque |
| `branding/` | wallpapers, logo y generadores PowerShell |
| `scripts/` | bootstrap, QEMU, USB y comprobaciones |
| `docs/` | documentación en español |

## Commits

Formato sugerido, en imperativo y en español:

```
hypr: añade animación al cambiar de workspace
plymouth: corrige el color del anillo exterior
docs: documenta el selector de temas
```

## Licencia

Al contribuir aceptas que tu aporte se publique bajo la licencia MIT del
proyecto (ver `LICENSE`).

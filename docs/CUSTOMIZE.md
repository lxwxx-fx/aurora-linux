# Personalizar Aurora

## Mapa rápido

| Quiero cambiar… | Archivo |
|---|---|
| Tema completo (paleta) | `aurora-theme` — ver [`THEMES.md`](THEMES.md) |
| Colores/animaciones | `archiso/airootfs/etc/skel/.config/hypr/hyprland.lua` + `hypr/theme.lua` |
| Barra | `.config/waybar/{config.jsonc,style.css}` |
| Lanzador | `.config/rofi/{config.rasi,aurora.rasi}` |
| Terminal | `.config/kitty/kitty.conf` |
| Notificaciones | `.config/swaync/{config.json,style.css}` |
| Bloqueo | `.config/hypr/hyprlock.conf` |
| Energía | `aurora-power` (menú Rofi generado en `/usr/local/bin`) |
| Fondos | `branding/wallpaper/` + `branding/generate.ps1` |
| Paquetes del live | `archiso/packages.x86_64` |
| Menús de arranque | `archiso/grub/grub.cfg`, `archiso/syslinux/syslinux.cfg` |
| Nombre/versión | `archiso/profiledef.sh` + lista de abajo |

Los dotfiles viven en `archiso/airootfs/etc/skel/`, así que cualquier usuario nuevo (y el live) los hereda. `install.sh` los copia también a `/etc/skel`.

## 1. Colores y animaciones

Edita el bloque `general`, `decoration` y `animations`:

```lua
hl.config({
    general = {
        col = {
            active_border = { colors = { "rgba(7DF9FFee)", "rgba(B388FFee)" }, angle = 45 },
        },
        gaps_out = 12,
    },
    animations = { enabled = true },
})

hl.curve("wind", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "wind", style = "slide" })
```

Recarga con `Súper + Mayús + R`. Para probar sin reiniciar sesión:

```bash
hyprctl reload
```

El modo recomendado es cambiar de tema con `aurora-theme` (o `Súper + T`), que
reescribe la paleta en todos los componentes de golpe. Para editarla a mano,
toca estos archivos:

* `hypr/theme.lua` (tabla con `accent1`, `accent2`, `accent3`, `inactive`, `shadow`)
* `waybar/style.css` (bloque entre `AURORA-THEME-BEGIN/END`)
* `rofi/aurora.rasi` (bloque `*`)
* `kitty/theme.conf` (`color0`…`color15`)
* `waybar/style.css`, `swaync/style.css` y (si tienes wlogout) `wlogout/style.css`
* `hyprlock.conf` (líneas con `# aurora:*`)

Detalles y cómo crear un tema nuevo: [`THEMES.md`](THEMES.md).

## 2. Fondos

```powershell
powershell -ExecutionPolicy Bypass -File branding/generate.ps1
```

Ajusta los arrays de colores al final del script (`New-Wallpaper ...`) y vuelve a copiar:

```bash
cp branding/wallpaper/*.png archiso/airootfs/usr/share/backgrounds/aurora/
```

La rotación es aleatoria (`Súper + W`). Para fijar uno:

```bash
awww img /usr/share/backgrounds/aurora/aurora-02.png --transition-type wipe
```

## 3. Paquetes

* **Live/ISO:** añade líneas a `archiso/packages.x86_64`.
* **Post-instalación:** `install.sh` usa esa misma lista y filtra los paquetes exclusivos del live (`LIVE_ONLY`). Si añades algo solo para el live, agrégalo también a ese array.
* **AUR:** no hay AUR en la ISO. Tras instalar, usa `paru`/`yay`; documenta el paquete en `docs/INSTALL.md`.

## 4. Atajos

En `hyprland.lua`:

```lua
hl.bind("SUPER + T", hl.dsp.exec_cmd("kitty -e btop"))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
```

Actualiza también `~/.config/hypr/scripts/keybinds.sh` para que la tarjeta (`Súper + A`) siga siendo útil.

## 5. Cambiar el nombre de la distro

Checklist (busca `Aurora` y `AURORA_2026`):

1. `archiso/profiledef.sh`: `iso_name`, `iso_label`, `iso_publisher`, `iso_application`, `iso_version`.
2. `archiso/grub/grub.cfg` y `archiso/syslinux/syslinux.cfg`: `archisolabel` (debe coincidir **exactamente** con `iso_label`; máx. 32 caracteres, sin espacios).
3. `archiso/airootfs/etc/os-release` (`NAME`, `PRETTY_NAME`, `ID`, URLs).
4. `archiso/airootfs/etc/{issue,motd}`, `etc/hostname`.
5. `archiso/grub/themes/aurora/theme.txt` y textos de menú.
6. `archiso/airootfs/usr/share/aurora/ascii.txt` (logo de fastfetch).
7. `README.md`, `docs/*`, `LICENSE`.
8. `install.sh`: mensajes y nombre del backup.
9. `Makefile`: ruta de `ISO`.

Después:

```bash
./scripts/check-profile.sh
sudo ./build.sh
```

## 6. Teclado y locale

* Live: `es_ES.UTF-8`, teclado `latam`.
* Cambiar teclado en `hyprland.lua` (`input.kb_layout`) y `etc/vconsole.conf` (`KEYMAP`).
* Cambiar idioma en `etc/locale.conf`; recuerda descomentar el locale en `customize_airootfs.sh`.

## 7. Login

* **Live:** autologin a Hyprland (`etc/greetd/config.toml`).
* **Instalado:** `install.sh` escribe greetd + `tuigreet --cmd start-hyprland`.
* Para volver a autologin en una instalación, edita `/etc/greetd/config.toml`:

```toml
[default_session]
command = "start-hyprland"
user = "tuusuario"
```

## 8. Añadir una sesión/instalador propio

Ya incluidos: Plymouth (tema `aurora`), selector de temas y menú de
instalación con archinstall.

Buenos siguientes pasos:

* `aurora-welcome`: app GTK con bienvenida, enlaces y selector de temas.
* `calamares`: instalador gráfico con branding (ver ROADMAP).
* Selector de fondos en Rofi con miniaturas.

## 9. Probar cambios sin reconstruir la ISO

Copia los dotfiles a tu home (en un Arch de pruebas):

```bash
cp -a archiso/airootfs/etc/skel/.config/. ~/.config/
sudo install -Dm755 archiso/airootfs/usr/local/bin/aurora-theme /usr/local/bin/aurora-theme
sudo cp -a archiso/airootfs/usr/share/backgrounds/aurora /usr/share/backgrounds/
hyprctl reload && pkill waybar && waybar &
```

Así iteras en segundos; reconstruye la ISO solo cuando el look esté cerrado.

# Temas de Aurora Linux

Aurora trae tres paletas listas y un selector que las aplica en todo el
escritorio en un segundo. No hay que reiniciar la sesión.

## Uso

```bash
aurora-theme                # muestra el tema activo
aurora-theme list           # borealis · nocturne · forest
aurora-theme nocturne       # aplica un tema concreto
aurora-theme next           # siguiente tema
aurora-theme prev           # anterior
```

Atajos y accesos:

| Acción | Cómo |
|---|---|
| Cambiar de tema | `Súper + T` |
| Cambiar de tema | Icono de paleta en Waybar (clic o scroll) |
| Fondo del tema | Se aplica solo con una transición `grow` de `awww` (o `swww`) |

El tema activo se guarda en `~/.config/aurora/theme`.

## Los tres temas

| Tema | Acentos | Fondo | Sensación |
|---|---|---|---|
| **Borealis** (por defecto) | cian `#7DF9FF` · violeta `#B388FF` · menta `#7CFFB2` | `#0A0E1A` | aurora polar, fría y luminosa |
| **Nocturne** | rosa `#FF7EB6` · violeta `#B388FF` · cian `#7DF9FF` | `#120A18` | neón nocturno, cálido |
| **Forest** | menta `#7CFFB2` · cian `#7DF9FF` · violeta `#B388FF` | `#07120F` | verde profundo, orgánico |

Cada tema también elige su wallpaper (`aurora-01/02/03.png`).

## Qué reescribe `aurora-theme`

| Archivo | Método |
|---|---|
| `~/.config/hypr/theme.lua` | se reescribe completo (tabla con `accent1`, `accent2`, `inactive`, `shadow`) |
| `~/.config/kitty/theme.conf` | se reescribe completo (colores ANSI) |
| `~/.config/waybar/style.css` | bloque entre `AURORA-THEME-BEGIN` y `AURORA-THEME-END` |
| `~/.config/swaync/style.css` | bloque entre marcadores |
| `~/.config/wlogout/style.css` | bloque entre marcadores (solo si tienes wlogout) |
| `~/.config/rofi/aurora.rasi` | variables `bg`, `bg-alt`, `fg`, `muted`, `accent`, `accent-2`, `urgent` |
| `~/.config/hypr/hyprlock.conf` | líneas etiquetadas con `# aurora:*` |
| Fondo de pantalla | `wallpaper.sh --set` + caché `~/.cache/aurora/last-wallpaper` |

Después de escribir, recarga las apps vivas cuando están disponibles:

* `hyprctl reload` para Hyprland.
* `pkill -USR2 -x waybar` para Waybar (recarga CSS).
* `swaync-client -rs` para SwayNC.

Si un comando no existe (por ejemplo al probar fuera de la sesión), se ignora.

## Añadir un tema propio

1. Añade el nombre a la lista:

   ```bash
   THEMES=(borealis nocturne forest mi-tema)
   ```

2. Crea su bloque en `load_palette()` dentro de
   `archiso/airootfs/usr/local/bin/aurora-theme`:

   ```bash
   mi-tema)
       NAME="Mi tema"
       ACCENT1="#FFAA00"; ACCENT2="#FF5500"; ACCENT3="#FFD700"
       BG="#0D0A05"; ALT="#1A1408"; OVERLAY="#2A1F0C"
       TEXT="#F5E9D6"; MUTED="#9B8A6B"
       WALLPAPER="mi-fondo.png"
       ;;
   ```

3. Copia el fondo a `/usr/share/backgrounds/aurora/` (o a
   `archiso/airootfs/usr/share/backgrounds/aurora/` para incluirlo en la ISO).

4. Prueba con `aurora-theme mi-tema` y luego `./scripts/check-profile.sh`.

> **Importante:** no borres los marcadores `AURORA-THEME-BEGIN/END`. Si lo
> haces, el selector dejará de actualizar ese archivo.

## Temas manuales sin el selector

Todo el estilo vive en los dotfiles de `archiso/airootfs/etc/skel/`:

* `hypr/theme.lua` — paleta de Hyprland (tabla Lua).
* `kitty/theme.conf` — colores de la terminal.
* `waybar/style.css` y `swaync/style.css` — bloques de color.
* `rofi/aurora.rasi` — variables de Rofi.

Puedes editarlos a mano; `aurora-theme` solo sobrescribe las zonas marcadas.

## Problemas frecuentes

| Síntoma | Solución |
|---|---|
| Waybar no cambia de color | `pkill -USR2 -x waybar` o reinicia la barra |
| Rofi mantiene colores viejos | vuelve a abrirlo (lee el `.rasi` al arrancar) |
| El fondo no cambia | comprueba `awww query` (o `swww query`); si falla, `awww-daemon &` |
| `aurora-theme: command not found` | `sudo install -Dm755 archiso/airootfs/usr/local/bin/aurora-theme /usr/local/bin/aurora-theme` |
| El tema no persiste tras reiniciar | no borres `~/.config/aurora/theme` |

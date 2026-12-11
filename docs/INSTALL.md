# Instalar Aurora Linux

## 1. Probar el live

Arranca el USB/ISO. Entras automáticamente en Hyprland como:

* usuario: **aurora**
* contraseña: **aurora**
* root: **aurora**

Conecta WiFi desde el icono de red de Waybar (abre `nm-connection-editor`) o:

```bash
nmtui
```

## 2. Instalar el sistema base

Abre un terminal (`Súper + Return`) y lanza:

```bash
archinstall
```

Recomendaciones:

* Perfil: **Minimal** (sin escritorio; Aurora lo aporta después).
* Kernel: `linux`.
* Red: NetworkManager.
* Usuario: crea el tuyo y añádelo a `wheel`.
* Gestor de arranque: GRUB o systemd-boot.
* Audio: PipeWire (opcional; Aurora lo instala igualmente).

> archinstall instala un Arch limpio. El escritorio Aurora se aplica en el paso 3.
>
> Si ya tienes otro gestor de sesión (GDM, SDDM, LightDM), desactívalo antes de
> aplicar Aurora para evitar conflictos: `sudo systemctl disable gdm` (o el que uses).

## 3. Aplicar Aurora al sistema instalado

### Opción A — sin salir del live (recomendada)

archinstall deja el sistema montado en `/mnt`. Comprueba con `findmnt /mnt` y aplica
el escritorio directamente:

```bash
sudo /usr/share/aurora/install/install.sh --root /mnt --user TUUSUARIO
```

El bundle vive dentro del sistema live (`/usr/share/aurora/install`), así que no
necesitas red adicional: se copia al destino y se ejecuta con `arch-chroot`.

Si `/mnt` ya no está montado, reinicia y usa la opción B.

### Opción B — desde el sistema instalado

Consigue el proyecto (git, USB o red) dentro del sistema recién instalado y:

```bash
sudo ./install.sh --user $USER
```

El script:

1. Instala los paquetes del escritorio (filtra los exclusivos del live).
2. Instala `aurora-theme` en `/usr/local/bin`.
3. Respalda tus configs actuales en `~/.config/aurora-backup-<fecha>`.
4. Copia dotfiles, fondos y recursos a tu home y a `/usr/share`.
5. Configura **Plymouth** (tema `aurora`, hook en `mkinitcpio.conf` y `splash` en
   la línea de comandos de GRUB) y regenera el initramfs.
6. Configura **greetd + tuigreet** y activa servicios.
7. Añade tu usuario a `wheel, video, audio, input, storage, network, rfkill`.

Reinicia: verás el splash de Plymouth y después greetd → **Hyprland**.

## 4. Primeros pasos

```bash
# atajos
Súper + A

# cambiar fondo (animado)
Súper + W

# cambiar de tema (Borealis · Nocturne · Forest)
Súper + T
aurora-theme list

# recargar Hyprland tras editar configs
Súper + Mayús + R
```

### Temas

`aurora-theme` reescribe la paleta de Hyprland, Waybar, Kitty, Rofi, SwayNC
y Hyprlock, y cambia el fondo con transición. El tema activo se guarda
en `~/.config/aurora/theme`. Detalles en [`THEMES.md`](THEMES.md).

### Teclado

El layout por defecto es `latam`. Cámbialo en `~/.config/hypr/hyprland.lua`:

```lua
hl.config({
    input = {
        kb_layout = "es",   -- latam | es | us ...
    },
})
```

Y en consola:

```bash
sudo localectl set-keymap la-latin1   # o es
```

### NVIDIA

Hyprland funciona mejor con el driver abierto en GPUs Turing+:

```bash
sudo pacman -S nvidia-open-dkms nvidia-utils
```

Añade a `~/.config/hypr/hyprland.lua`:

```lua
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
```

Reinicia. En GPUs antiguas usa `nvidia-dkms` y consulta la wiki de Hyprland.

## Desinstalar / volver atrás

* Restaura tus configs desde `~/.config/aurora-backup-*`.
* Cambia el gestor de sesión (`systemctl disable greetd`, habilita el tuyo).
* Los paquetes instalados puedes revisarlos con `pacman -Qe`.

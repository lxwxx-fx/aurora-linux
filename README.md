# Aurora Linux

[![CI](https://github.com/lxwxx-fx/aurora-linux/actions/workflows/ci.yml/badge.svg)](https://github.com/lxwxx-fx/aurora-linux/actions/workflows/ci.yml)
[![Licencia: MIT](https://img.shields.io/badge/licencia-MIT-7DF9FF.svg)](LICENSE)
![Versión](https://img.shields.io/badge/versi%C3%B3n-2026.1%20Borealis-B388FF.svg)

**Una distro Arch + Hyprland construida para sentirse viva.** Animaciones suaves, blur, esquinas redondeadas, barra de audio reactiva, splash de arranque y un sistema de temas fácil de personalizar.

![Fondo Aurora](branding/wallpaper/aurora-01.png)

> Estado: **v0.2 «Polaris»** — perfil archiso funcional + escritorio completo + Plymouth + temas. Probada en VM y hardware con GPU Intel/AMD.

---

## ✨ Qué incluye

| Área | Detalle |
|---|---|
| Base | Arch Linux x86_64, kernel `linux`, firmware libre |
| Escritorio | Hyprland (Wayland) con blur, sombras, bordes animados y transiciones |
| Barra | Waybar transparente con blur, workspaces en píldora y visualizador **cava** |
| Lanzador | Rofi con tema Aurora |
| Terminal | Kitty con paleta Aurora y opacidad |
| Notificaciones | SwayNC con centro de control |
| Bloqueo | Hyprlock animado con reloj |
| Energía | Menú de energía con Rofi (5 acciones) |
| Fondos | 3 wallpapers originales + rotación animada con `awww` |
| Temas | 3 paletas (`borealis`, `nocturne`, `forest`) con `aurora-theme` en vivo |
| Arranque | Plymouth con logo orbital y progreso luminoso |
| Login | greetd (autologin en live, `tuigreet` al instalar) |
| Instalador | `archinstall` incluido en la ISO |

### Paleta

| Rol | Hex |
|---|---|
| Fondo profundo | `#05070F` |
| Superficie | `#0A0E1A` |
| Texto | `#C8D3F5` |
| Cian aurora | `#7DF9FF` |
| Violeta | `#B388FF` |
| Rosa | `#FF7EB6` |
| Menta | `#7CFFB2` |

---

## 🚀 Inicio rápido

### Opción A — Arch Linux (nativo)

```bash
# 0. Si copiaste el proyecto desde Windows, restaura los permisos:
chmod +x build.sh install.sh scripts/*.sh \
  archiso/airootfs/root/customize_airootfs.sh \
  archiso/airootfs/usr/local/bin/aurora-* \
  archiso/airootfs/etc/skel/.config/hypr/scripts/*.sh

# 1. Dependencias (Arch)
sudo ./scripts/bootstrap-host.sh

# 2. Compilar (20–60 min, ~20 GB libres)
sudo ./build.sh

# 3. Probar en QEMU (UEFI + aceleración GL)
./scripts/run-qemu.sh

# 4. Grabar a USB
sudo ./scripts/make-usb.sh --device /dev/sdX
```

### Opción B — Kali, Debian, Ubuntu o Fedora (Docker)

No necesitas Arch ni `pacman` en el host:

```bash
sudo apt install -y docker.io          # Kali/Debian
sudo systemctl enable --now docker
./scripts/build-docker.sh              # compila en un contenedor Arch
./scripts/run-qemu.sh                  # probar (qemu + ovmf en el host)
```

Detalles y solución de problemas: [`docs/BUILD.md`](docs/BUILD.md).

Usuario live: **aurora** · contraseña: **aurora** · root: **aurora**

Al arrancar entras directo a Hyprland. Atajos: `Súper + Return` (terminal), `Súper + R` (apps), `Súper + T` (tema), `Súper + W` (fondo), `Súper + A` (ayuda), `Súper + Esc` (energía).

### Temas

```bash
aurora-theme list       # borealis · nocturne · forest
aurora-theme nocturne   # aplica la paleta en Hyprland, Waybar, Kitty, Rofi…
```

`aurora-theme` reescribe solo las zonas marcadas de cada config y recarga
Waybar/Hyprland en caliente. Guía completa en [`docs/THEMES.md`](docs/THEMES.md).

---

## 🧱 Estructura

```
.
├── archiso/                 # perfil mkarchiso
│   ├── profiledef.sh
│   ├── packages.x86_64
│   ├── pacman.conf
│   ├── grub/                # menú UEFI + tema
│   ├── syslinux/            # menú BIOS
│   └── airootfs/            # sistema live (dotfiles en etc/skel)
├── branding/                # wallpapers + generadores (PowerShell)
├── docs/                    # BUILD · DESIGN · CUSTOMIZE · INSTALL · THEMES · ROADMAP
├── scripts/                 # bootstrap, qemu, usb, check
├── build.sh
├── install.sh               # aplica Aurora a un Arch ya instalado
└── Makefile
```

---

## 🎨 Personalizar

* **Colores y animaciones:** `.../.config/hypr/hyprland.conf` + `hypr/theme.conf`
* **Temas:** `aurora-theme` y [`docs/THEMES.md`](docs/THEMES.md)
* **Barra:** `.../.config/waybar/style.css` y `config.jsonc`
* **Fondos:** `branding/wallpaper/` + `branding/generate.ps1`
* **Splash:** `branding/generate-plymouth.ps1` + `usr/share/plymouth/themes/aurora/`
* **Guía completa:** [`docs/CUSTOMIZE.md`](docs/CUSTOMIZE.md)

Tras instalar, el escritorio se aplica con:

```bash
sudo ./install.sh --user tuusuario
```

(o desde el bundle incluido en la ISO: `/usr/share/aurora/install/install.sh`).

---

## 📚 Documentación

| Documento | Contenido |
|---|---|
| [`docs/BUILD.md`](docs/BUILD.md) | Compilación, Docker/WSL2, problemas comunes |
| [`docs/INSTALL.md`](docs/INSTALL.md) | Uso del live, archinstall y post-instalación |
| [`docs/DESIGN.md`](docs/DESIGN.md) | Identidad, paleta, tipografía y motion spec |
| [`docs/CUSTOMIZE.md`](docs/CUSTOMIZE.md) | Cambiar nombre, colores, paquetes, atajos |
| [`docs/THEMES.md`](docs/THEMES.md) | Selector de temas y cómo crear uno propio |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Próximas versiones |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Flujo de trabajo, estilo y validaciones |

---

## ⚠️ Requisitos de hardware

* CPU x86_64 con SSE4.2 · 4 GB RAM (8 GB recomendado)
* GPU Intel/AMD con Mesa (Wayland nativo). NVIDIA: usa `nvidia-open-dkms` + variables de entorno documentadas en `docs/INSTALL.md`.
* UEFI o BIOS legacy · USB de 8 GB

---

## 📄 Licencia

MIT. Los wallpapers y la marca «Aurora Linux» son parte de este proyecto.

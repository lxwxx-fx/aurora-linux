# Diseño — Aurora Linux

## Idea

Aurora no es «otro Arch con un tema oscuro». La referencia es el cielo polar: **capas translúcidas, luz que se mueve y superficies que respiran**. Cada animación debe sentirse como una corriente de aire, no como un rebote.

Principios:

1. **Oscuro, nunca negro plano.** El fondo siempre tiene profundidad (degradados, blur, brillo).
2. **Color con intención.** El cian y el violeta son acentos; el rosa se reserva para energía/urgencia.
3. **Movimiento corto y suave.** Las ventanas entran con un «pop» elástico; los espacios se deslizan.
4. **Legibilidad primero.** Contraste alto en texto; los acentos nunca sustituyen al texto principal.
5. **Personalizable por archivos.** Nada de editores propietarios: todo es texto plano.

## Paleta

| Token | Hex | Uso |
|---|---|---|
| `ink` | `#05070F` | Fondo raíz, menús de arranque |
| `surface` | `#0A0E1A` | Ventanas, barra, terminal |
| `elevated` | `#141B2E` | Tarjetas, notificaciones |
| `overlay` | `#1A2238` | Hover, inputs, pestañas |
| `text` | `#C8D3F5` | Texto principal |
| `text-muted` | `#6B7899` | Texto secundario |
| `accent-cyan` | `#7DF9FF` | Foco, bordes activos, progreso |
| `accent-violet` | `#B388FF` | Selección, degradados |
| `accent-pink` | `#FF7EB6` | Errores, energía, crítico |
| `accent-mint` | `#7CFFB2` | Éxito, batería cargando |
| `warning` | `#FFC777` | Avisos |

Regla de degradado: **cian → violeta (135º)**. El rosa solo aparece en el tercer punto o en estados de alerta.

## Tipografía

| Rol | Fuente | Tamaño |
|---|---|---|
| UI | Inter | 11–13 px |
| Títulos | Inter SemiBold | 15–18 px |
| Terminal / código | JetBrainsMono Nerd Font | 11.5 px |
| Reloj de bloqueo | JetBrainsMono Nerd Font | 120 px |
| Iconos | JetBrainsMono Nerd Font (glifos) | 13–16 px |

Los glifos Nerd Font se usan solo para iconos funcionales (red, audio, batería, energía).

## Motion spec

| Token | Valor | Dónde |
|---|---|---|
| `wind` | `0.05, 0.9, 0.1, 1.05` | espacios, capas |
| `winIn` | `0.1, 1.1, 0.1, 1.1` | apertura de ventanas |
| `winOut` | `0.3, -0.3, 0, 1` | cierre de ventanas |
| `smooth` | `0.25, 0.8, 0.25, 1` | fades, UI |
| `liner` | `1, 1, 1, 1` | borde animado en loop |

Duraciones:

* Micro-interacciones (hover, pills): **200–250 ms**.
* Ventanas: **~350 ms** con `popin 80%`.
* Espacios de trabajo: **~450 ms** con deslizamiento.
* Fondo de pantalla: **1.2 s** (`grow` desde la esquina inferior derecha).

> Todo se define en `~/.config/hypr/hyprland.conf`, bloque `animations`.

## Componentes

### Waybar
Tres píldoras flotantes (izquierda/centro/derecha) sobre fondo translúcido, borde cian al 14 %, radio 16 px, sombra suave. El workspace activo usa el degradado cian→violeta con texto oscuro. El centro es un visualizador **cava** de 14 barras.

### Rofi
Ventana de 720 px, radio 18 px, borde cian de 2 px, fondo `#0A0E1A` al 93 %. Resultado seleccionado con fondo `overlay` y texto cian.

### SwayNC
Centro de control de 380 px, tarjetas elevadas con borde izquierdo según severidad (cian/violeta/rosa).

### Hyprlock
Fondo desenfocado del wallpaper, reloj de 120 px, input con borde cian y esquinas de 14 px.

### Wlogout
Cuadrícula de 4 botones con iconos oficiales, hover cian translúcido.

## Fondos

Tres variantes generadas por `branding/generate.ps1`:

| Archivo | Sensación |
|---|---|
| `aurora-01.png` | Cian + violeta + menta, la identidad principal |
| `aurora-02.png` | Rosa + violeta, ambiente nocturno cálido |
| `aurora-03.png` | Verde menta profundo, bosque polar |

Reglas: sin texto, sin logos, gradientes suaves, estrellas sutiles, viñeta perimetral. El 70 % central debe quedar lo bastante oscuro para leer ventanas encima.

## Voz y marca

* Nombre: **Aurora Linux** · edición **Borealis**.
* Lema: «vive en movimiento».
* Tono: cercano, técnico, sin hype. Español neutro en docs y UI.
* Logo: arcos superpuestos cian/violeta/rosa (`branding/logo-aurora.svg`).

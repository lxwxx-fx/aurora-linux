-- ════════════════════════════════════════════════════════════════
--  Aurora Linux · Hyprland
--  Paleta: cian #7DF9FF · violeta #B388FF · rosa #FF7EB6
--  Edita este archivo y recarga con: Super + Shift + R
-- ════════════════════════════════════════════════════════════════

local theme = require("theme")

local mainMod = "SUPER"
local terminal = "kitty"
local fileManager = "thunar"
local browser = "firefox"
local menu = "rofi -show drun"

-- ── Monitor ─────────────────────────────────────────────────────
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- ── Entorno ─────────────────────────────────────────────────────
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- ── Arranque ────────────────────────────────────────────────────
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("~/.config/hypr/scripts/wallpaper.sh --init")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swaync")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("xdg-user-dirs-update")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-- ── General ─────────────────────────────────────────────────────
hl.config({
    general = {
        gaps_in         = 5,
        gaps_out        = 12,
        border_size     = 2,
        col = {
            active_border   = { colors = { theme.accent1, theme.accent2 }, angle = 45 },
            inactive_border = theme.inactive,
        },
        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    -- ── Decoración ──────────────────────────────────────────────
    decoration = {
        rounding         = 14,
        active_opacity   = 1.0,
        inactive_opacity = 0.94,
        fullscreen_opacity = 1.0,

        blur = {
            enabled        = true,
            size           = 6,
            passes         = 3,
            ignore_opacity = true,
            xray           = false,
            noise          = 0.02,
            contrast       = 1.0,
            brightness     = 1.0,
        },

        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            color        = theme.shadow,
        },
    },

    -- ── Animaciones ─────────────────────────────────────────────
    animations = {
        enabled = true,
    },

    -- ── Entrada ─────────────────────────────────────────────────
    input = {
        kb_layout  = "latam",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",
        follow_mouse       = 1,
        sensitivity        = 0,
        numlock_by_default = true,

        touchpad = {
            natural_scroll      = true,
            tap_to_click        = true,
            disable_while_typing = true,
            drag_lock           = 1,
        },
    },

    -- ── Varios ──────────────────────────────────────────────────
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        focus_on_activate       = true,
    },

    debug = {
        vfr = true,
    },
})

-- ── Curvas ──────────────────────────────────────────────────────
hl.curve("wind",   { type = "bezier", points = { {0.05, 0.9},   {0.1,  1.05}  } })
hl.curve("winIn",  { type = "bezier", points = { {0.10, 1.10},  {0.1,  1.10}  } })
hl.curve("winOut", { type = "bezier", points = { {0.30, -0.30}, {0.00, 1.00}  } })
hl.curve("smooth", { type = "bezier", points = { {0.25, 0.80},  {0.25, 1.00}  } })
hl.curve("liner",  { type = "bezier", points = { {1.00, 1.00},  {1.00, 1.00}  } })

hl.animation({ leaf = "windows",        enabled = true, speed = 6,  bezier = "winIn",  style = "popin 80%" })
hl.animation({ leaf = "windowsOut",     enabled = true, speed = 5,  bezier = "winOut", style = "popin 80%" })
hl.animation({ leaf = "windowsMove",    enabled = true, speed = 5,  bezier = "wind" })
hl.animation({ leaf = "border",         enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle",    enabled = true, speed = 90, bezier = "liner", style = "loop" })
hl.animation({ leaf = "fade",           enabled = true, speed = 8,  bezier = "smooth" })
hl.animation({ leaf = "fadeOut",        enabled = true, speed = 6,  bezier = "smooth" })
hl.animation({ leaf = "workspaces",     enabled = true, speed = 7,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6, bezier = "smooth", style = "slidevert" })
hl.animation({ leaf = "layers",         enabled = true, speed = 5,  bezier = "wind",   style = "fade" })

-- ── Gestos ──────────────────────────────────────────────────────
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- ── Atajos ──────────────────────────────────────────────────────
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exit())
hl.bind(mainMod .. " + E",      hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + R",      hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + A",      hl.dsp.exec_cmd("~/.config/hypr/scripts/keybinds.sh"))
hl.bind(mainMod .. " + V",      hl.dsp.window.float())
hl.bind(mainMod .. " + P",      hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",      hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F",      hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + L",      hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + N",      hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("aurora-power"))
hl.bind(mainMod .. " + W",      hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper.sh"))
hl.bind(mainMod .. " + T",      hl.dsp.exec_cmd("aurora-theme next"))
hl.bind(mainMod .. " + C",      hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config())

-- Ventanas
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Espacios de trabajo
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + grave",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + grave", hl.dsp.window.move({ workspace = "special:magic" }))

-- Multimedia y brillo
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("pamixer -i 5"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("pamixer -d 5"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("pamixer -t"),    { locked = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("pamixer --default-source -t"), { locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- Capturas y portapapeles
hl.bind("Print", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]]))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd([[grim -g "$(slurp)" - | swappy -f -]]))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd([[cliphist list | rofi -dmenu -p "Portapapeles" | cliphist decode | wl-copy]]))

-- ── Reglas de ventana ───────────────────────────────────────────
hl.window_rule({ match = { class = "^(kitty)$" }, opacity = "0.94 0.88" })
hl.window_rule({ match = { class = "^(thunar)$" }, opacity = "0.96 0.90" })
hl.window_rule({
    match  = { class = "^(pavucontrol)$" },
    float  = true,
    size   = { "monitor_w * 0.6", "monitor_h * 0.6" },
    center = true,
})
hl.window_rule({ match = { class = "^(nm-connection-editor)$" }, float = true, center = true })
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true, center = true })

-- ── Capas (waybar, rofi, notificaciones) ────────────────────────
hl.layer_rule({ match = { namespace = "waybar" }, blur = true })
hl.layer_rule({ match = { namespace = "rofi" }, blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ match = { namespace = "swaync-control-center" }, blur = true })
hl.layer_rule({ match = { namespace = "swaync-notification-window" }, blur = true })

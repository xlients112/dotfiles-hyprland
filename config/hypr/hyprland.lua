-- === MONITOR ===
hl.monitor({
    output        = "",
    mode          = "preferred",
    position      = "auto",
    scale         = 1,
})

-- === ENVIRONMENT VARIABLES ===
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- === PROGRAMS ===
local terminal    = [[sh -c 'WINIT_UNIX_BACKEND=wayland alacritty || foot -e bash']]
local fileManager = "dolphin"
local menu        = "rofi -show drun"

-- === GENERAL, DECORATION, BLUR & RENDER ===
hl.config({
    general = {
        layout           = "dwindle",
        gaps_in          = 6,
        gaps_out         = 10,
        border_size      = 1,
        resize_on_border = false,
        allow_tearing    = false,
        col = {
	active_border   = "rgba(ffffffff)", -- Putih solid untuk window yang aktif
        inactive_border = "rgba(ffffff33)",
        },
    },
    dwindle = {
        preserve_split      = true,
        smart_split         = false,
        default_split_ratio = 1.0,
    },
    decoration = {
        rounding         = 12,
        rounding_power   = 2,
        active_opacity   = 0.85,
        inactive_opacity = 0.78,
        shadow = {
            enabled      = true,
            range        = 14,
            render_power = 3,
            color        = 0x77000000,
        },
        blur = {
            enabled           = true,
            size              = 8,
            passes            = 2,
            new_optimizations = true,
            vibrancy          = 0.25,
            ignore_opacity    = true,
        },
    },
    animations = {
        enabled = true,
    },
    input = {
        kb_layout               = "us",
        follow_mouse            = 1,
        sensitivity             = 0,
        emulate_discrete_scroll = 0,
        accel_profile           = "custom",
        scroll_points           = "0.1 0.0 3.0 6.0 10.0",
        scroll_factor           = 5.0,
        touchpad = {
            natural_scroll = false,
            scroll_factor  = 5.0,
        },
    },
    cursor = {
        invisible           = true,
        no_hardware_cursors = 1,
        hide_on_touch       = false,
        hide_on_key_press   = false,
    },
    render = {
        use_fp16       = 0,
        cm_enabled     = true,
        direct_scanout = 0,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        background_color        = 0xff1e1e2e,
    },
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
    debug = {
        damage_tracking = 2,
        suppress_errors = true,
    },
})

-- === CURVES & ANIMATIONS ===
hl.curve("hyprSpring",    { type = "spring", mass = 1, stiffness = 260, damping = 22 })
hl.curve("hyprQuint",     { type = "bezier", points = { {0.22, 1.0}, {0.36, 1.0} } })
hl.curve("hyprOvershoot", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })

hl.animation({ leaf = "global",           enabled = true, speed = 7,   bezier = "hyprQuint" })
hl.animation({ leaf = "windows",          enabled = true, speed = 5,   spring = "hyprSpring", style = "popin 85%" })
hl.animation({ leaf = "windowsIn",        enabled = true, speed = 4.5, bezier = "hyprOvershoot", style = "popin 82%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 3.5, bezier = "hyprQuint",  style = "popin 85%" })
hl.animation({ leaf = "windowsMove",      enabled = true, speed = 4.5, spring = "hyprSpring" })
hl.animation({ leaf = "fade",             enabled = true, speed = 3.5, bezier = "hyprQuint" })
hl.animation({ leaf = "border",           enabled = true, speed = 6,   bezier = "hyprQuint" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 4.5, bezier = "hyprOvershoot", style = "slidefade 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4.5, bezier = "hyprOvershoot", style = "slidefadevert 20%" })

-- === WINDOW & LAYER RULES ===
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.window_rule({
    name    = "term-blur",
    match   = { class = "^(foot|Alacritty)$" },
    opacity = { 0.82, 0.75 },
    blur    = true,
})

hl.layer_rule({
    name         = "quickshell-blur",
    match        = { namespace = "^quickshell$" },
    blur         = true,
    ignore_alpha = 0.2,
})

-- === AUTOSTART ===
hl.on("hyprland.start", function()
    hl.exec_cmd([[sh -c 'sleep 1.5 && QT_QPA_PLATFORM=wayland quickshell > $PREFIX/tmp/quickshell.log 2>&1 &']])
    hl.exec_cmd("~/.local/bin/clip-sync.sh")

    hl.exec_cmd([[sh -c '[ -f ~/.cache/last_wallpaper ] && swaybg -i "$(cat ~/.cache/last_wallpaper)" -m fill &']])
end)

-- === KEYBINDS (MOD = ALT) ===
local mainMod = "ALT"

-- Terminal, Launcher, & Window Actions (HANYA SATU bind untuk ALT + Q!)
hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Space",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + Q",         hl.dsp.window.close())
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd("~/.local/bin/wall-picker"))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("hyprctl dispatch exit"))
hl.bind(mainMod .. " + R",         hl.dsp.exec_cmd("hyprctl reload"))

-- Tiling, Floating (Langsung Jadi Kotak Tengah), & Fullscreen
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))

-- 2. Bind Mod + T cukup toggle floating saja
hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))

--   hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
--    hl.dispatch(hl.dsp.window.resize_active("exact 750 480"))
--    hl.dispatch(hl.dsp.window.center())

hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Navigasi Fokus Window (Arrow & Vim H/J/K/L)
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + H",     hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L",     hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K",     hl.dsp.focus({ direction = "up" }))

-- hl.bind(mainMod .. " + Shift + S", hl.dsp.exec("scrot ~/ss_$(date +%s).png && pcmanfm ~"))


-- Tukar Posisi Window
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.swap({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + H",     hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L",     hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K",     hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J",     hl.dsp.window.swap({ direction = "down" }))

-- Workspace 1 - 9 & Scratchpad
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))

-- Scroll Workspace & Mouse Drag/Resize
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })


hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd([[
  sh -c '
    sleep 3
    TMP="/data/data/com.termux/files/usr/tmp/ss_tmp.jpg"
    NAME="Screenshot_$(date +"%Y-%m-%d_%H-%M-%S").jpg"
    ffmpeg -y -f x11grab -video_size 1280x720 -i :0.0 -frames:v 1 -q:v 2 -update 1 "$TMP" || exit 1
    SAVE=$(zenity --file-selection --save --filename="$NAME")
    if [ -n "$SAVE" ]; then
      mv "$TMP" "$SAVE"
      notify-send "Screenshot" "Disimpan ke $SAVE"
    else
      rm -f "$TMP"
    fi
  '
]]))



-- Hyprland Lua Configuration
-- Migrated from .conf files in HLconfigs/

------------------
---- MONITORS ----
------------------

local monitor = os.getenv("GRANITE_MONITOR")
if monitor and monitor ~= "" then
    hl.monitor({
        output = monitor,
        mode = os.getenv("GRANITE_MONITOR_MODE") or "preferred",
        position = os.getenv("GRANITE_MONITOR_POSITION") or "auto",
        scale = tonumber(os.getenv("GRANITE_MONITOR_SCALE")) or 1,
    })
end

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})


---------------------
---- MY PROGRAMS ----
---------------------

local configHome = os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")
local terminal = os.getenv("GRANITE_TERMINAL") or "kitty"
local fileManager = os.getenv("GRANITE_FILE_MANAGER") or "thunar"
local browser = os.getenv("GRANITE_BROWSER") or "zen-browser"
local cursor = os.getenv("GRANITE_CURSOR") or "Bibata-Modern-Ice"
local menu = "rofi -show drun"
local mainMod = "SUPER"

local prefs = {}
local settings = io.open(configHome .. "/granite-local/ui.conf", "r")
if settings then
    for line in settings:lines() do
        local key, value = line:match("^(%w+)=(%w+)$")
        if key then prefs[key] = value end
    end
    settings:close()
end
local ok, matugen_colors = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/colors.lua")
local rofi_bg = (ok and matugen_colors.rofi_bg) or "#1c1e22"
local blur = prefs.blur == "on" and prefs.focus ~= "on"
hl.env("GRANITE_ROFI_BG", blur and (rofi_bg .. "d1") or rofi_bg)
local shaders = { nightlight = true, grayscale = true, crt = true, filmgrain = true }
local shader = shaders[prefs.shader] and (configHome .. "/hypr/shaders/" .. prefs.shader .. ".glsl") or ""

local function configScript(path)
    local fullPath = configHome .. "/" .. path
    return "'" .. fullPath:gsub("'", "'\\''") .. "'"
end


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function () 
    -- Services
    if prefs.waybar ~= "off" and prefs.focus ~= "on" then hl.exec_cmd("waybar") end
    hl.exec_cmd("awww-daemon & disown")
    hl.exec_cmd("command -v vicinae >/dev/null && vicinae server")
    hl.exec_cmd("hypridle & disown")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("systemctl --user start mpd-mpris")
    hl.exec_cmd("swayosd-server & disown")
    hl.exec_cmd("swaync")

    -- Desktop environment
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- Appearance
    hl.exec_cmd("gsettings set org.gnome.desktop.interface cursor-size 24")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XMODIFIERS", "@im=fcitx")
hl.env("XCURSOR_THEME", cursor)
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", cursor)
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
hl.env("QT_STYLE_OVERRIDE", "breeze")
hl.env("QT_SCALE_FACTOR", "0.9")


-----------------------
---- LOOK AND FEEL ----
-----------------------

local ok, matugen_colors = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/colors.lua")
local active_border = (ok and matugen_colors.active_border) or "rgb(eceef2)"
local inactive_border = (ok and matugen_colors.inactive_border) or "rgb(343840)"
local group_active = active_border
local group_inactive = inactive_border

hl.config({
    general = {
        gaps_in = prefs.focus == "on" and 0 or (prefs.gaps == "loose" and 15 or 4),
        gaps_out = prefs.focus == "on" and 0 or (prefs.gaps == "loose" and 20 or 6),
        border_size = 1,
        col = {
            active_border = active_border,
            inactive_border = inactive_border,
        },
        resize_on_border = true,
        allow_tearing = false,
        layout = "scrolling",
    },

    scrolling = {
        column_width = 0.8,
        fullscreen_on_one_column = false,
    },

    decoration = {
        rounding = prefs.focus == "on" and 0 or 12,
        rounding_power = 2.0,
        dim_inactive = prefs.focus ~= "on",
        dim_strength = 0.06,
        active_opacity = blur and 0.85 or 1.0,
        inactive_opacity = blur and 0.75 or 1.0,
        screen_shader = shader,

        blur = {
            enabled = blur,
            size = 8,
            passes = 2,
            new_optimizations = true,
            ignore_opacity = true,
            xray = false,
        },

        shadow = {
            enabled = true,
            range = 32,
            render_power = 3,
            color = "rgba(00000050)",
        },
    },

    group = {
        col = {
            border_active = active_border,
            border_inactive = inactive_border,
        },

        groupbar = {
            font_family = "GeistMono Nerd Font Propo",
            font_size = 13,
            height = 24,
            render_titles = true,
            scrolling = true,
            gradients = true,
            col = {
                active = group_active,
                inactive = group_inactive,
            },
            text_color = "rgba(1e1e2eff)",
        },
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },

    xwayland = {
        force_zero_scaling = true,
    },
})

-- Animations
hl.curve("fast", { type = "bezier", points = { {0.18, 0.8}, {0.22, 1} } })
hl.curve("defaultBezier", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })

hl.animation({ leaf = "windowsIn", enabled = prefs.animations ~= "off", speed = 4, bezier = "defaultBezier", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = prefs.animations ~= "off", speed = 2, bezier = "fast", style = "popin 100%" })
hl.animation({ leaf = "windowsMove", enabled = prefs.animations ~= "off", speed = 2, bezier = "fast" })
hl.animation({ leaf = "fade", enabled = prefs.animations ~= "off", speed = 2, bezier = "fast" })
hl.animation({ leaf = "fadeIn", enabled = prefs.animations ~= "off", speed = 2, bezier = "fast" })
hl.animation({ leaf = "fadeOut", enabled = prefs.animations ~= "off", speed = 2, bezier = "fast" })
hl.animation({ leaf = "workspaces", enabled = prefs.animations ~= "off", speed = 4, bezier = "defaultBezier", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = prefs.animations ~= "off", speed = 3, bezier = "defaultBezier", style = "fade" })
hl.animation({ leaf = "layers", enabled = prefs.animations ~= "off", speed = 2, bezier = "fast", style = "fade" })


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0.3,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})


---------------------
---- KEYBINDINGS ----
---------------------

-- System
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal)) -- [desc: Open Terminal]
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock")) -- [desc: Lock Screen]
hl.bind(mainMod .. " + Q", hl.dsp.window.close()) -- [desc: Close Window]
hl.bind(mainMod .. " + X", hl.dsp.exit()) -- [desc: Exit Hyprland]
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("swaync-client -t")) -- [desc: Toggle Notification Center]
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager)) -- [desc: File Manager]
hl.bind(mainMod .. " + ALT + N", hl.dsp.exec_cmd(configScript("rofi/scripts/wifi_menu.sh"))) -- [desc: Network Manager]
hl.bind(mainMod .. " + ALT + B", hl.dsp.exec_cmd("kitty --class bluetui -e bluetui")) -- [desc: Bluetooth Manager]

-- Applications
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(browser)) -- [desc: Zen Browser]
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("obsidian")) -- [desc: Obsidian]
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("codium")) -- [desc: VS Code]

-- Rofi
hl.bind(mainMod .. " + TAB", hl.dsp.exec_cmd(configScript("rofi/scripts/overview.sh"))) -- [desc: Window Overview]
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(configScript("rofi/scripts/dashboard.sh"))) -- [desc: System Dashboard]
hl.bind(mainMod .. " + ALT + 4", hl.dsp.exec_cmd(configScript("granite/annotate.sh"))) -- [desc: Annotate Screenshot]
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(menu)) -- [desc: App Menu]
hl.bind(mainMod .. " + SLASH", hl.dsp.exec_cmd(configScript("rofi/scripts/clipboard.sh"))) -- [desc: Clipboard History]
hl.bind(mainMod .. " + PERIOD", hl.dsp.exec_cmd(configScript("rofi/scripts/emoji.sh"))) -- [desc: Emoji Picker]
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(configScript("rofi/scripts/wallpaper_menu.sh"))) -- [desc: Wallpaper Menu]
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd(configScript("rofi/scripts/music_menu.sh"))) -- [desc: Music Menu]
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.exec_cmd(configScript("rofi/scripts/power_menu.sh"))) -- [desc: Power Menu]
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(configScript("rofi/scripts/package_menu.sh"))) -- [desc: Package Menu]
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(configScript("rofi/scripts/audio_switcher.sh"))) -- [desc: Audio Switcher]
hl.bind(mainMod .. " + H", hl.dsp.exec_cmd(configScript("rofi/scripts/granite_keys.sh"))) -- [desc: Cheat Sheet]
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.exec_cmd(configScript("rofi/scripts/file_manager.sh"))) -- [desc: File Manager Menu]
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd(configScript("rofi/scripts/ui_menu.sh"))) -- [desc: Granite Menu]

-- Scripts
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd(configScript("granite/drive.sh"))) -- [desc: Mount Drive]
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(configScript("granite/backupdrive.sh"))) -- [desc: Backup Drive]
local refreshUI = 'pkill -u "$(id -u)" -x -USR2 waybar; swaync-client -rs'
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(refreshUI)) -- [desc: Refresh UI]

hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(configScript("granite/toggle_power.sh"))) -- [desc: Power Profile]

-- Screenshots
hl.bind(mainMod .. " + ALT + 1", hl.dsp.exec_cmd("hyprshot -m output")) -- [desc: Screenshot Screen]
hl.bind(mainMod .. " + ALT + 2", hl.dsp.exec_cmd("hyprshot -m window")) -- [desc: Screenshot Window]
hl.bind(mainMod .. " + ALT + 3", hl.dsp.exec_cmd("hyprshot -m region --freeze")) -- [desc: Screenshot Selection]

-- Window management
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" })) -- [desc: Toggle Float]
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen()) -- [desc: Toggle Fullscreen]
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" })) -- [desc: Focus Left]
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" })) -- [desc: Focus Right]
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" })) -- [desc: Focus Up]
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" })) -- [desc: Focus Down]
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.window.pin()) -- [desc: Pin Window]

-- Scrolling layout controls
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.layout("swapcol r"))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.layout("colresize +0.1"))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.layout("colresize -0.1"))
hl.bind(mainMod .. " + SHIFT + RETURN",hl.dsp.layout("colresize 1.0"))
hl.bind(mainMod .. " + mouse_down", hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + mouse_up",   hl.dsp.window.cycle_next({ next = false }))

-- Workspaces
hl.bind(mainMod .. " + grave",     hl.dsp.exec_cmd("sh -c 'pgrep -f \"kitty --class scratchpad\" >/dev/null || kitty --class scratchpad & hyprctl dispatch togglespecialworkspace scratchpad'")) -- [desc: Toggle Scratchpad Terminal]
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + ALT + S",   hl.dsp.window.move({ workspace = "+0" }))

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimedia
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"),       { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("swayosd-client --brightness raise"),          { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("swayosd-client --brightness lower"),          { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("swayosd-client --playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("swayosd-client --playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("swayosd-client --playerctl previous"),   { locked = true })
hl.bind("XF86AudioStop",  hl.dsp.exec_cmd("swayosd-client --playerctl stop"),       { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    name = "suppress-maximize",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

hl.window_rule({
    name = "no-blur-empty",
    match = { class = "^()$", title = "^()$" },
    no_blur = true,
})

-- Thunar
hl.window_rule({
    name = "thunar-ops",
    match = { class = "^(thunar)$", title = "^(File Operation Progress)$" },
    float = true,
})
hl.window_rule({
    name = "thunar-confirm",
    match = { class = "^(thunar)$", title = "^(Confirm to replace files)$" },
    float = true,
})
hl.window_rule({
    name = "thunar-rename",
    match = { class = "^(thunar)$", title = "^(Rename.*)$" },
    float = true,
    center = true,
    size = "400 150",
})

-- File pickers
hl.window_rule({
    name = "gtk-portal",
    match = { class = "^(xdg-desktop-portal-gtk)$" },
    float = true,
    size = "800 500",
    center = true,
})

-- Layer rules
local layers_to_blur = {
    { name = "rofi-blur", match = "rofi", alpha = 0.5 },
    -- { name = "waybar-blur", match = "waybar", alpha = 0.5 },
    { name = "hyprlock-blur", match = "hyprlock", alpha = 0.2 },
    { name = "swaync-notify-blur", match = "swaync-notification-window", alpha = 0.2 },
    { name = "swaync-cc-blur", match = "swaync-control-center", alpha = 0.2 },

}

hl.window_rule({
    name = "htop-float",
    match = { class = "^(htop-float)$" },
    float = true,
    size = "820 480",
    move = "100%-836 56",
})

for _, layer in ipairs(layers_to_blur) do
    hl.layer_rule({
        name = layer.name,
        match = { namespace = layer.match },
        blur = blur,
        ignore_alpha = layer.alpha,
    })
end

-- Picture-in-picture
hl.window_rule({
    name = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin = true,
    no_initial_focus = true,
    size = "324 181",
    move = "(monitor_w-329) (monitor_h-212)",
    animation = "slide right",
    keep_aspect_ratio = true,
})

-- Special workspace
hl.workspace_rule({
    workspace = "special:magic",
    gaps_out = { top = 60, right = 150, bottom = 60, left = 150 },
    gaps_in = 15,
})
hl.window_rule({
    name = "magic-move",
    match = { workspace = "special:magic" },
    move = "10% 5%",
    size = "80% 50%",
})

-- Connectivity
hl.window_rule({
    name = "nmtui",
    match = { class = "^(nmtui)$" },
    float = true,
    size = "950 600",
    center = true,
})
hl.window_rule({
    name = "bluetui",
    match = { class = "^(bluetui)$" },
    float = true,
    size = "900 500",
    center = true,
})

-- Terminal modules
hl.window_rule({
    name = "update-terminal",
    match = { class = "^(update-terminal)$" },
    float = true,
    center = true,
    size = "1000 600",
})

-- Sushi
hl.window_rule({
    name = "sushi",
    match = { class = "^(org.gnome.NautilusPreviewer)$" },
    float = true,
    center = true,
    size = "800 600",
})

-- Media and browsers stay opaque
hl.window_rule({
    name = "opaque-media",
    match = { class = "^(zen-browser|mpv|vlc)$" },
    opacity = "1.0 override",
})

-- Scratchpad terminal
hl.window_rule({
    name = "scratchpad",
    match = { class = "^(scratchpad)$" },
    float = true,
    size = "75% 55%",
    move = "12.5% 5%",
    workspace = "special:scratchpad",
})

-- Audio control
hl.window_rule({
    name = "pavucontrol",
    match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol)$" },
    float = true,
    size = "850 550",
    center = true,
})


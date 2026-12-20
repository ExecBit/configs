local env = {
    -- XDG Desktop Portal
    XDG_CURRENT_DESKTOP = "Hyprland",
    XDG_SESSION_TYPE    = "wayland",
    XDG_SESSION_DESKTOP = "Hyprland",

    -- Qt
    QT_QPA_PLATFORM                     = "wayland;xcb",
    QT_QPA_PLATFORMTHEME                = "qt6ct",
    QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",
    QT_AUTO_SCREEN_SCALE_FACTOR         = "1",

    -- Gtk
    GDK_SCALE   = "1",
    GDK_BACKEND = "wayland,x11,*",

    -- Cursor
    XCURSOR_SIZE = "24",

    -- AppImage
    APPIMAGELAUNCHER_DISABLE = "1",

    -- SDL
    SDL_VIDEODRIVER = "wayland",
}

for name, value in pairs(env) do
    hl.env(name, value)
end

----------------
---- PROFILE ----
----------------

local function cachedProfileName()
    local fh = io.open(os.getenv("HOME") .. "/.cache/hypr_profile", "r")
    if not fh then
        return nil
    end
    local line = fh:read("*l") or ""
    fh:close()
    return line:match("%S+")
end

local function loadProfile(name)
    if not name or not name:match("^[%w_%-]+$") then
        return nil
    end
    local ok, profile = pcall(require, "profiles." .. name)
    if ok and type(profile) == "table" then
        return profile
    end
    return nil
end

-- active profile (selected via scripts/profile_switch.sh), fallback: default
local profile = loadProfile(cachedProfileName()) or loadProfile("default") or {}

-- Monitor
for _, monitor in ipairs(profile.monitors or {}) do
    hl.monitor(monitor)
end

----------------
---- APPEARANCE ----
----------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 5,
        border_size = 2,
        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
    },
    gestures = {
        workspace_swipe_distance = 300,
        workspace_swipe_cancel_ratio = 0.3,
        workspace_swipe_create_new = false,
        workspace_swipe_direction_lock = true,
    },
    binds = {
        movefocus_cycles_fullscreen = 1,
    },
    misc = {
        allow_session_lock_restore = 1,
        mouse_move_enables_dpms = true,
        key_press_enables_dpms = true,
    },
    decoration = {
        rounding           = 10,
        active_opacity     = 1.0,
        inactive_opacity   = 1.0,
        fullscreen_opacity = 1.0,
        blur = {
            enabled             = true,
            size                = 6,
            passes              = 2,
            new_optimizations   = true,
            ignore_opacity      = true,
            xray                = true,
        },
        shadow = {
            enabled      = true,
            range        = 30,
            render_power = 3,
            color        = 0x66000000,
        },
    },
})

----------------
---- ANIMATION ----
----------------

local curves = {
    md3_decel     = { 0.05, 0.7, 0.1, 1 },
    md3_accel     = { 0.3, 0, 0.8, 0.15 },
    menu_decel    = { 0.1, 1, 0, 1 },
    menu_accel    = { 0.38, 0.04, 1, 0.07 },
}

for name, p in pairs(curves) do
    hl.curve(name, { type = "bezier", points = { { p[1], p[2] }, { p[3], p[4] } } })
end

-- { speed (1/10 s), bezier, style }
local animations = {
    windows          = { 3, "md3_decel", "popin 60%" },
    windowsIn        = { 3, "md3_decel", "popin 60%" },
    windowsOut       = { 3, "md3_accel", "popin 60%" },
    border           = { 10, "default" },
    fade             = { 3, "md3_decel" },
    layersIn         = { 3, "menu_decel", "slide" },
    layersOut        = { 1.6, "menu_accel" },
    fadeLayersIn     = { 2, "menu_decel" },
    fadeLayersOut    = { 4.5, "menu_accel" },
    workspaces       = { 7, "menu_decel", "slide" },
    specialWorkspace = { 3, "md3_decel", "slidevert" },
}

for leaf, anim in pairs(animations) do
    hl.animation({
        leaf = leaf,
        enabled = true,
        speed = anim[1],
        bezier = anim[2],
        style = anim[3],
    })
end

----------------
---- INPUT ----
----------------

local input = {
    kb_layout  = "us,ru",
    kb_options = "grp:win_space_toggle", -- profiles override per-keyboard

    follow_mouse  = 1,
    sensitivity   = 0, -- pointer speed: -1.0 - 1.0, 0 = no modification

    touchpad = {
        natural_scroll          = true,
        middle_button_emulation = true,
        clickfinger_behavior    = false,
        disable_while_typing    = true,
        scroll_factor           = 1.0,
    },
}

for key, value in pairs(profile.input or {}) do
    input[key] = value
end

hl.config({ input = input })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local function maximizeGesture(direction, action)
    hl.gesture({
        fingers = 3,
        direction = direction,
        action = function()
            hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = action }))
        end,
    })
end

maximizeGesture("up", "set")
maximizeGesture("down", "unset")

require("binds")

----------------
---- AUTOSTART ----
----------------

local autostart = profile.autostart or {
    "waybar",
    "hyprpaper",
    "hypridle",
    "nm-applet --indicator",
    "blueman-applet",
    "swaync",
    "systemctl --user start hyprpolkitagent",
    "command -v cliphist >/dev/null && wl-paste --watch cliphist store",
    "hyprctl setcursor Bibata-Modern-Ice 24",
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP",
}

hl.on("hyprland.start", function()
    for _, cmd in ipairs(autostart) do
        hl.exec_cmd(cmd)
    end
end)

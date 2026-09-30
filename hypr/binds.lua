-- Keybindings (migrated from conf/bindings.conf)

local MAIN  = "ALT"    -- was $mainMod = LALT
local SEC   = "SUPER"  -- was $secondaryMod

----------------
---- WINDOWS ----
----------------

hl.bind(MAIN .. " + q", hl.dsp.exec_cmd("alacritty"))
hl.bind(MAIN .. " + c", hl.dsp.window.close())                       -- was killactive
hl.bind(MAIN .. " + m", hl.dsp.exit())
hl.bind(MAIN .. " + v", hl.dsp.window.float({ action = "toggle" }))  -- was togglefloating
hl.bind(MAIN .. " + e", hl.dsp.exec_cmd("fuzzel"))
hl.bind(SEC  .. " + l", hl.dsp.exec_cmd("hyprlock"))
hl.bind(MAIN .. " + w", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

hl.bind(SEC  .. " + SHIFT + s", hl.dsp.exec_cmd(
    [[grim -g "$(slurp)" -t ppm - | satty --filename - --fullscreen --output-filename ~/Pictures/Screenshots/satty-$(date '+%Y%m%d-%H:%M:%S').png]]
))
hl.bind(MAIN .. " + Print", hl.dsp.exec_cmd("grimblast --notify copysave active"))

hl.bind(SEC  .. " + SHIFT + m", hl.dsp.exec_cmd("~/.config/hypr/scripts/profile_switch.sh"))
hl.bind(SEC  .. " + CTRL + r", hl.dispatch("reload"))                -- was: exec hyprctl reload

----------------
---- FOCUS ----
----------------

local focusDirections = { h = "left", j = "down", k = "up", l = "right" }

for key, dir in pairs(focusDirections) do
    hl.bind(MAIN .. " + " .. key, hl.dsp.focus({ direction = dir }))
end

----------------
---- WORKSPACES ----
----------------

-- switch workspaces with MAIN + [0-9] / move window with MAIN + SHIFT + [0-9]
for ws = 1, 10 do
    local key = tostring(ws % 10)
    hl.bind(MAIN .. " + " .. key, hl.dsp.focus({ workspace = ws }))
    hl.bind(MAIN .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
end

-- scroll through existing workspaces
hl.bind(MAIN .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(MAIN .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- move/resize with MAIN + LMB/RMB
hl.bind(MAIN .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(MAIN .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- rename current workspace via fuzzel
hl.bind(MAIN .. " + SHIFT + r", hl.dsp.exec_cmd(
    [[current_id=$(hyprctl activeworkspace -j | jq '.id') && new_name=$(fuzzel --dmenu --prompt="Имя таба ($current_id): ") && [ ! -z "$new_name" ] && hyprctl dispatch renameworkspace $current_id "$new_name"]]
))

-- TODO event triggered by all lid switch
-- hl.bind("switch:on:lid_switch", function()
--     hl.dispatch("exec", "hyprlock && systemctl suspend")
-- end)

----------------
---- MEDIA KEYS ----
----------------

local media = {
    XF86MonBrightnessUp   = "brightnessctl -q s +10%",          -- increase brightness by 10%
    XF86MonBrightnessDown = "brightnessctl -q s 10%-",          -- reduce brightness by 10%
    XF86AudioRaiseVolume  = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+",
    XF86AudioLowerVolume  = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
    XF86AudioMute         = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
    XF86AudioPlay         = "playerctl play-pause",
    XF86AudioPause        = "playerctl pause",
    XF86AudioNext         = "playerctl next",
    XF86AudioPrev         = "playerctl previous",
    XF86AudioMicMute      = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
    XF86Lock              = "hyprlock",
}

for key, cmd in pairs(media) do
    hl.bind(key, hl.dsp.exec_cmd(cmd))
end

-- keyboard backlight
hl.bind("code:238", hl.dsp.exec_cmd("brightnessctl -d smc::kbd_backlight s +10"))
hl.bind("code:237", hl.dsp.exec_cmd("brightnessctl -d smc::kbd_backlight s 10-"))

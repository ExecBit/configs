local MAIN  = "ALT"
local SEC   = "SUPER"

----------------
---- WINDOWS ----
----------------

hl.bind(MAIN .. " + q", hl.dsp.exec_cmd("alacritty"))
hl.bind(MAIN .. " + c", hl.dsp.window.close())
hl.bind(MAIN .. " + m", hl.dsp.exit())
hl.bind(MAIN .. " + v", hl.dsp.window.float({ action = "toggle" }))
hl.bind(MAIN .. " + e", hl.dsp.exec_cmd("fuzzel"))
hl.bind(SEC  .. " + l", hl.dsp.exec_cmd("hyprlock"))
hl.bind(MAIN .. " + w", hl.dsp.window.fullscreen({ mode = "maximized" }))

hl.bind(SEC .. " + SHIFT + s", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh area"))
hl.bind(MAIN .. " + Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot.sh window"))

hl.bind(SEC  .. " + SHIFT + m", hl.dsp.exec_cmd("~/.config/hypr/scripts/profile_switch.sh"))
hl.bind(SEC  .. " + CTRL + r", hl.dsp.reload_config())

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

hl.bind(MAIN .. " + SHIFT + r", function()
    local workspace = hl.get_active_workspace()
    if workspace then
        hl.exec_cmd("~/.config/hypr/scripts/rename.sh " .. workspace.id)
    end
end)

-- Lid events must also work while the session is locked.
local lidOptions = { locked = true, ignore_mods = true, dont_inhibit = true }
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("~/.config/hypr/scripts/lock.sh --lid-close"), lidOptions)
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("~/.config/hypr/scripts/lock.sh --lid-open"), lidOptions)

----------------
---- MEDIA KEYS ----
----------------

local adjustments = {
    XF86MonBrightnessUp   = "~/.config/hypr/scripts/brightness.sh up",
    XF86MonBrightnessDown = "~/.config/hypr/scripts/brightness.sh down",
    XF86AudioRaiseVolume  = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+",
    XF86AudioLowerVolume  = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",
}

for key, cmd in pairs(adjustments) do
    hl.bind(key, hl.dsp.exec_cmd(cmd), { locked = true, repeating = true })
end

local media = {
    XF86AudioMute         = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
    XF86AudioPlay         = "playerctl play-pause",
    XF86AudioPause        = "playerctl pause",
    XF86AudioNext         = "playerctl next",
    XF86AudioPrev         = "playerctl previous",
    XF86AudioMicMute      = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
    XF86ScreenSaver       = "hyprlock",
}

for key, cmd in pairs(media) do
    hl.bind(key, hl.dsp.exec_cmd(cmd))
end

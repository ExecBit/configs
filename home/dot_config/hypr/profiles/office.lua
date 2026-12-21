-- "Office" profile (dual HDMI, side-by-side)
-- Section semantics (same as the old file-overlay): a section defined here
-- replaces the base one from hyprland.lua; omitted sections fall back to base.

return {
    monitors = {
        { output = "HDMI-A-1", mode = "1920x1080@60", position = "0x0",    scale = 1 },
        { output = "HDMI-A-2", mode = "1920x1080@60", position = "1920x0", scale = 1 },
    },

    input = {
        kb_options = "grp:win_space_toggle, ctrl:swapcaps",
    },
}

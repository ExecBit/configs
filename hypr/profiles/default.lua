-- "Default" profile
-- Section semantics (same as the old file-overlay): a section defined here
-- replaces the base one from hyprland.lua; omitted sections fall back to base.

return {
    monitors = {
        { output = "", mode = "preferred", position = "auto", scale = 1 },
    },

    input = {
        kb_options = "grp:win_space_toggle, ctrl:swapcaps",
    },
}

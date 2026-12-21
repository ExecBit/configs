-- "Home" profile

return {
    monitors = {
        { output = "DP-2",     mode = "2560x1440@165.0", position = "1080x187", scale = 1.25 },
        { output = "HDMI-A-1", mode = "1920x1080@60.0",  position = "0x0",      scale = 1.0, transform = 1 },
        { output = "HDMI-A-2", mode = "1920x1080@60.0",  position = "3128x259", scale = 1.0 },
    },
    -- input: same as base (no override)
}

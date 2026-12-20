#!/usr/bin/env bash
set -euo pipefail

directory="$HOME/Pictures/Screenshots"
mkdir -p "$directory"

case "$1" in
    area)
        area=$(slurp) || exit 0
        grim -g "$area" -t ppm - | satty -f - --fullscreen \
            -o "$directory/satty-%Y%m%d-%H:%M:%S.png"
        ;;
    window)
        area=$(hyprctl -j activewindow | jq -er '
            select(.size[0] > 0 and .size[1] > 0) |
            "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
        file="$directory/window-$(date +%Y%m%d-%H%M%S-%N).png"
        grim -g "$area" "$file"
        wl-copy --type image/png < "$file"
        notify-send "Снимок окна скопирован" "$file"
        ;;
    *) exit 2 ;;
esac

#!/usr/bin/env bash
set -eu

case "${1:-}" in
    up)   direction=1 ;;
    down) direction=-1 ;;
    *)    exit 2 ;;
esac

# Имя устройства amdgpu_bl* может измениться после перезагрузки.
panels=(/sys/class/backlight/amdgpu_bl*)
panel=${panels[0]}
device=${panel##*/}

# При удержании клавиши не запускаем два изменения одновременно.
exec 9>"$XDG_RUNTIME_DIR/hypr-brightness.lock"
flock -n 9 || exit 0

read -r max < "$panel/max_brightness"
read -r current < "$panel/brightness"
minimum=$(( (max + 99) / 100 ))
step=$(( (max * 5 + 50) / 100 ))
target=$(( current + direction * step ))
if (( target < minimum )); then target=$minimum; fi
if (( target > max )); then target=$max; fi
if (( target == current )); then exit 0; fi

if command -v brightnessctl >/dev/null; then
    exec brightnessctl -q -d "$device" set "$target"
fi

exec busctl --system call org.freedesktop.login1 /org/freedesktop/login1/session/auto \
    org.freedesktop.login1.Session SetBrightness ssu backlight "$device" "$target"

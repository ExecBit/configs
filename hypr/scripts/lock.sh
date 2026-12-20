#!/usr/bin/env bash
# При открытии крышки включаем экран, даже если зарядку уже отключили.
lid_marker="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/lid-dpms"

restore_display() {
    hyprctl dispatch 'hl.dsp.dpms({action = "on"})' && rm -f "$lid_marker"
}

if [[ $1 == --lid-open ]]; then
    [[ -e "$lid_marker" ]] || exit 0
    restore_display
    exit
fi

if [[ $1 == --lid-close ]]; then
    [[ $(< /sys/class/power_supply/AC/online) == 1 ]] || exit 0

    if ! pidof -q hyprlock; then
        hyprlock --grace 0 --immediate-render &
    fi

    # Ждём подтверждения от Hyprland. Если блокировка не удалась, экран оставляем включённым.
    for ((attempt = 0; attempt < 100; attempt++)); do
        if [[ $(hyprctl locked) == true ]]; then
            lid_state=/proc/acpi/button/lid/LID/state
            [[ $(< "$lid_state") == *closed ]] || exit 0
            touch "$lid_marker" || exit 1
            hyprctl dispatch 'hl.dsp.dpms({action = "off"})' || exit 1
            # Крышку могли открыть во время выполнения команды.
            [[ $(< "$lid_state") == *closed ]] || restore_display
            exit 0
        fi
        sleep 0.05
    done
    exit 1
fi

# Обычная автоблокировка: гасим мониторы через 60 секунд.

# Защита от двойного запуска
[ -n "$(pidof hyprlock)" ] && exit 0

# Все профили используют us,ru. Меняем группу только на основной клавиатуре.
keyboard=$(hyprctl -j devices | jq -r '.keyboards[] | select(.main and (.active_keymap | contains("Russian"))) | .name')
if [[ -n $keyboard ]]; then
    hyprctl switchxkblayout "$keyboard" 0 || keyboard=""
fi

hyprlock &
LOCK_PID=$!

( sleep 60; hyprctl dispatch 'hl.dsp.dpms({action = "off"})' ) &
TIMER_PID=$!

wait "$LOCK_PID"

kill "$TIMER_PID" 2>/dev/null
wait "$TIMER_PID" 2>/dev/null

hyprctl dispatch 'hl.dsp.dpms({action = "on"})' >/dev/null 2>&1

if [[ -n $keyboard ]]; then
    hyprctl switchxkblayout "$keyboard" 1
fi

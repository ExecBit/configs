#!/usr/bin/env bash
# При открытии крышки включаем экран, даже если зарядку уже отключили.
lid_marker="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/lid-dpms"
if [[ $1 == --lid-close || $1 == --lid-open ]]; then
    exec 2>>"${lid_marker%/*}/lid.log"
    printf '%(%F %T)T %s\n' -1 "$1" >&2
fi

restore_display() {
    hyprctl dispatch 'hl.dsp.dpms({action = "on"})' && rm -f "$lid_marker"
}

if [[ $1 == --lid-open ]]; then
    [[ -e "$lid_marker" ]] || exit 0
    restore_display
    exit
fi

if [[ $1 == --lid-close ]]; then
    if ! pidof -q hyprlock; then
        hyprlock --grace 0 --immediate-render &
    fi

    # Ждём подтверждения от Hyprland. Если блокировка не удалась, экран оставляем включённым.
    for ((attempt = 0; attempt < 100; attempt++)); do
        locked=$(hyprctl locked)
        if [[ $locked == true ]]; then
            break
        fi
        sleep 0.05
    done
    if (( attempt == 100 )); then
        echo "Lock timeout, hyprctl locked: $locked" >&2
        exit 1
    fi

    # За время блокировки питание могло измениться.
    ac_online=$(< /sys/class/power_supply/AC/online) || exit 1
    lid_state=/proc/acpi/button/lid/LID/state
    echo "Locked, AC=$ac_online, $(< "$lid_state")" >&2
    [[ $(< "$lid_state") == *closed ]] || exit 0
    touch "$lid_marker" || exit 1
    case "$ac_online" in
        0)
            [[ $(< "$lid_state") == *closed ]] || { restore_display; exit 0; }
            systemctl suspend || { restore_display; exit 1; }
            ;;
        1)
            hyprctl dispatch 'hl.dsp.dpms({action = "off"})' || exit 1
            # Крышку могли открыть во время выполнения команды.
            [[ $(< "$lid_state") == *closed ]] || restore_display
            ;;
        *) rm -f "$lid_marker"; exit 1 ;;
    esac
    exit 0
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

#!/usr/bin/env bash
# Блокировка экрана: форсирует английскую раскладку, гасит мониторы через 60 сек,
# при разблокировке включает мониторы и возвращает прежнюю раскладку.

# Защита от двойного запуска
[ -n "$(pidof hyprlock)" ] && exit 0

PREV_RU=0
ACTIVE="$(hyprctl devices -j 2>/dev/null | jq -r '[.keyboards[] | select(.main==true)] | first | .active_keymap')"
case "$ACTIVE" in *Russian*) PREV_RU=1 ;; esac

# Детерминированно форсим EN: применение другого значения kb_layout
# пересоздаёт xkb-state, который стартует с группы 0 (первая раскладка = us)
hyprctl keyword input:kb_layout us >/dev/null 2>&1
hyprctl keyword input:kb_layout us,ru >/dev/null 2>&1

hyprlock &
LOCK_PID=$!

( sleep 60; hyprctl dispatch dpms off ) &
TIMER_PID=$!

wait "$LOCK_PID"

kill "$TIMER_PID" 2>/dev/null
wait "$TIMER_PID" 2>/dev/null

hyprctl dispatch dpms on >/dev/null 2>&1

# Вернуть русскую раскладку, если она была активна до блокировки
if [ "$PREV_RU" = 1 ]; then
    hyprctl keyword input:kb_layout ru,us >/dev/null 2>&1
fi

#!/usr/bin/python3
"""Waybar stream and click handler for ThinkPad platform profiles."""
import fcntl
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import time

PROFILE = Path("/sys/class/platform-profile/platform-profile-0/profile")
AC = Path("/sys/class/power_supply/AC/online")
BATTERY = Path("/sys/class/power_supply/BAT0")
STATE = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")) / "waybar-power-source"
DEFAULTS = {"0": "low-power", "1": "performance"}  # AC/online: 0 = battery, 1 = mains
ICONS = {"low-power": "󰌪", "balanced": "󰾅", "performance": "󰓅"}
MODES = tuple(ICONS)
SETUP = "Для переключения выполни в терминале ~/.config/waybar/enable-power-profile"


def read(path):
    try:
        return path.read_text().strip()
    except OSError:
        return ""


def target(action, current, source):
    if action == "auto":
        return DEFAULTS.get(source)
    if current not in MODES:
        return None
    i = MODES.index(current)
    if action == "next":
        return MODES[(i + 1) % len(MODES)]
    if action == "up":
        return MODES[min(i + 1, len(MODES) - 1)]
    if action == "down":
        return MODES[max(i - 1, 0)]
    return None


def update(action):
    if not os.access(PROFILE, os.W_OK):
        return read(PROFILE), read(AC), SETUP
    # All monitor instances and mouse events share the last observed AC state.
    with STATE.open("a+") as state:
        fcntl.flock(state, fcntl.LOCK_EX)
        state.seek(0)
        last = state.read().strip()
        source = read(AC)
        current = read(PROFILE)
        if current not in MODES:
            return current, source, "Профиль недоступен"
        if action == "watch" and source != last:
            action = "auto"
        desired = target(action, current, source)
        if desired and current != desired:
            try:
                PROFILE.write_text(desired + "\n")
            except OSError:
                return read(PROFILE), source, "Не удалось переключить профиль"
            current = read(PROFILE)
            if current != desired:
                return current, source, "Прошивка не применила профиль"
        if source in DEFAULTS and last != source:
            state.seek(0)
            state.truncate()
            state.write(source)
        return current, source, ""


def render(current, source, error):
    lines = [current if current in MODES else "Питание"]
    if source == "0":
        watts = read(BATTERY / "power_now")
        if watts.isdecimal() and read(BATTERY / "status") == "Discharging":
            lines.append(f"От батареи · {int(watts) / 1e6:.1f} Вт")
        else:
            lines.append("От батареи")
    elif source == "1":
        lines.append("От сети")
    if error:
        lines.append(error)
    else:
        lines.append("ЛКМ — сменить профиль · колесо — выше/ниже")
        if source in DEFAULTS:
            lines.append("ПКМ — вернуть " + DEFAULTS[source])
    return {"text": ICONS.get(current, "?"), "class": current if current in MODES else "unknown",
            "tooltip": "\n".join(lines)}


if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else "watch"
    if action == "watch":
        signal.signal(signal.SIGPIPE, signal.SIG_DFL)
        while True:
            print(json.dumps(render(*update(action)), ensure_ascii=False), flush=True)
            time.sleep(1)
    elif action in ("next", "up", "down", "auto"):
        _, _, message = update(action)
        if message:
            subprocess.run(["notify-send", "Профиль питания", message], check=False)
            sys.exit(1)
    else:
        sys.exit("Expected watch, next, up, down or auto")

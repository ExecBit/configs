#!/usr/bin/env bash
set -eu

id=$1
[[ $id =~ ^-?[0-9]+$ ]] || exit 1
name=$(fuzzel --dmenu --prompt="Имя таба ($id): " </dev/null) || exit 0
[[ -n $name ]] || exit 0

# Quote the name as a Lua string before passing it to the compositor.
quoted=$(lua -e 'print(string.format("%q", io.read("*a")))' < <(printf %s "$name"))
hyprctl dispatch "hl.dsp.workspace.rename({workspace = \"$id\", name = $quoted})"

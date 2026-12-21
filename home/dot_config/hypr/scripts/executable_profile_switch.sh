#!/bin/bash
# Select a profile (profiles/<name>.lua). The lua config reads the active
# profile from the cache file on load/reload — no file copying needed.

PROFILES_DIR="$HOME/.config/hypr/profiles"
CACHE_FILE="$HOME/.cache/hypr_profile"

# Read currently active profile
CURRENT="default"
if [ -f "$CACHE_FILE" ]; then
    CURRENT=$(cat "$CACHE_FILE")
fi

# List available profiles
PROFILE_LIST=""
for f in "$PROFILES_DIR"/*.lua; do
    [ -e "$f" ] || continue
    NAME=$(basename "$f" .lua)
    if [ "$NAME" = "$CURRENT" ]; then
        PROFILE_LIST+="[✓] ${NAME}\n"
    else
        PROFILE_LIST+="${NAME}\n"
    fi
done

SELECTED=$(printf "%b" "$PROFILE_LIST" | fuzzel --dmenu --prompt="Profile: " | sed 's/^\[✓\] //')

if [ -z "$SELECTED" ]; then
    exit 0
fi

if [[ ! $SELECTED =~ ^[a-zA-Z0-9_-]+$ || ! -f "$PROFILES_DIR/$SELECTED.lua" ]]; then
    exit 1
fi

# Save active profile and let the lua config pick it up
mkdir -p "$HOME/.cache" || exit 1
echo "$SELECTED" > "$CACHE_FILE" || exit 1
hyprctl reload

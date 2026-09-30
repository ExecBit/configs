#!/bin/bash
# Select a profile (profiles/<name>.lua). The lua config reads the active
# profile from the cache file on load/reload — no file copying needed.

PROFILES_DIR="$HOME/.config/hypr/profiles"
CACHE_FILE="$HOME/.cache/hypr_profile"

# Read currently active profile
CURRENT=""
if [ -f "$CACHE_FILE" ]; then
    CURRENT=$(cat "$CACHE_FILE")
fi

# List available profiles (excluding default)
PROFILE_LIST=""
for f in "$PROFILES_DIR"/*.lua; do
    [ -e "$f" ] || continue
    NAME=$(basename "$f" .lua)
    [ "$NAME" = "default" ] && continue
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

if [ ! -f "$PROFILES_DIR/${SELECTED}.lua" ]; then
    exit 1
fi

# Save active profile and let the lua config pick it up
echo "$SELECTED" > "$CACHE_FILE"
hyprctl reload

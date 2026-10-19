#!/bin/bash

THEME_FILE="/tmp/theme-mode"
WAYBAR_CONFIG="$HOME/.config/waybar"

if [ ! -f "$THEME_FILE" ]; then
    echo "dark" > "$THEME_FILE"
    CURRENT="dark"
else
    CURRENT=$(cat "$THEME_FILE")
fi

if [ "$CURRENT" = "dark" ]; then
    NEW_THEME="light"
    NEW_ICON="󰌞"
else
    NEW_THEME="dark"
    NEW_ICON="󰔎"
fi

CSS_FILE="$WAYBAR_CONFIG/styles/waybar-style-$NEW_THEME.css"

if [ ! -f "$CSS_FILE" ]; then
    echo "Error: CSS file not found at $CSS_FILE"
    exit 1
fi

echo "$NEW_THEME" > "$THEME_FILE"
echo "$NEW_ICON" > "$THEME_FILE.icon"

cp "$CSS_FILE" "$WAYBAR_CONFIG/style.css"

pkill -SIGUSR2 waybar 2>/dev/null || true

"$HOME/.local/bin/toggle-gtk-theme.sh" "$NEW_THEME" || true

echo "Theme switched to $NEW_THEME"

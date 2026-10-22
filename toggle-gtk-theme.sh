#!/bin/bash
set -eu

mode="${1:?usage: toggle-gtk-theme.sh light|dark}"
g3="$HOME/.config/gtk-3.0"
g4="$HOME/.config/gtk-4.0"
wofi="$HOME/.config/wofi"
catppuccin_css=/usr/share/themes/catppuccin-mocha-lavender-standard+default/gtk-4.0/gtk.css

set_key() {
    sed -i "s|^$2=.*|$2=$3|" "$1"
}

if [ "$mode" = "light" ]; then
    set_key "$g3/settings.ini" gtk-theme-name Adwaita
    set_key "$g4/settings.ini" gtk-theme-name Adwaita
    set_key "$g3/settings.ini" gtk-application-prefer-dark-theme 0
    set_key "$g4/settings.ini" gtk-application-prefer-dark-theme 0
    cp "$g3/gtk.light.css" "$g3/gtk.css"
    rm -f "$g4/gtk.css"
    cp "$g4/gtk.light.css" "$g4/gtk.css"
    gsettings set org.gnome.desktop.interface color-scheme prefer-light 2>/dev/null || true
    cp "$wofi/style-light.css" "$wofi/style.css"
else
    set_key "$g3/settings.ini" gtk-theme-name Nordic
    set_key "$g4/settings.ini" gtk-theme-name catppuccin-mocha-lavender-standard+default
    set_key "$g3/settings.ini" gtk-application-prefer-dark-theme 1
    set_key "$g4/settings.ini" gtk-application-prefer-dark-theme 1
    cp "$g3/gtk.dark.css" "$g3/gtk.css"
    rm -f "$g4/gtk.css"
    ln -s "$catppuccin_css" "$g4/gtk.css"
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark 2>/dev/null || true
    cp "$wofi/style-dark.css" "$wofi/style.css"
fi
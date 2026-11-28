# bin

<p align="center">
  Small, practical shell scripts for a Linux desktop running Waybar and PipeWire.
</p>

<p align="center">
  <a href="https://github.com/xodo2fast4u/bin/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/license-MIT-2E8B57?style=for-the-badge" alt="License: MIT" />
  </a>
  <a href="https://www.gnu.org/software/bash/">
    <img src="https://img.shields.io/badge/shell-Bash-4EAA25?logo=gnu-bash&logoColor=white&style=for-the-badge" alt="Bash" />
  </a>
  <a href="https://github.com/xodo2fast4u/bin">
    <img src="https://img.shields.io/badge/status-active-2ECC71?style=for-the-badge" alt="Status: active" />
  </a>
</p>

A collection of desktop automation scripts used by Xodobyte's Linux setup.
The scripts handle theme switching and audio controls, and are designed to
work together with Waybar, GTK, Wofi and notification daemons.

## Scripts

| Script | Purpose |
| --- | --- |
| [`toggle-theme.sh`](./toggle-theme.sh) | Switches the desktop between light and dark themes, updates Waybar and calls the GTK theme helper. |
| [`toggle-gtk-theme.sh`](./toggle-gtk-theme.sh) | Applies GTK 3/4, GNOME color-scheme, and Wofi styles for a selected theme. |
| [`volume.sh`](./volume.sh) | Changes the default PipeWire sink volume or mute state and sends a notification. |

## Features

- Switches the Waybar stylesheet and reloads Waybar
- Remembers the current theme in `/tmp/theme-mode`
- Updates GTK 3/4 and Wofi styles
- Uses Adwaita for the light theme
- Uses Nordic and Catppuccin Mocha Lavender for the dark theme
- Controls the default PipeWire audio sink
- Shows volume and mute notifications through `notify-send`

## Requirements

### Theme switching

- Bash
- `waybar`
- GTK 3 and GTK 4
- Wofi
- `gsettings`
- [Nordic GTK theme](https://github.com/EliverLara/Nordic)
- [Catppuccin GTK theme](https://github.com/catppuccin/gtk)
- A Catppuccin GTK 4 CSS file installed at:

  ```text
  /usr/share/themes/catppuccin-mocha-lavender-standard+default/gtk-4.0/gtk.css
  ```

The scripts assume that Waybar, GTK and Wofi configuration files already exist.
The theme helper can be changed to match a different desktop setup.

### Volume control

- Bash
- PipeWire
- `wpctl`
- `notify-send`
- A notification daemon such as Dunst

## Installation

Clone the repository:

```bash
git clone https://github.com/xodo2fast4u/bin.git
cd bin
```

Make the scripts executable:

```bash
chmod +x toggle-theme.sh toggle-gtk-theme.sh volume.sh
```

For use from Waybar or desktop shortcuts, place or symlink the scripts in a
directory on `PATH`, such as `~/.local/bin`:

```bash
mkdir -p ~/.local/bin
ln -sf "$PWD/toggle-theme.sh" ~/.local/bin/toggle-theme.sh
ln -sf "$PWD/toggle-gtk-theme.sh" ~/.local/bin/toggle-gtk-theme.sh
ln -sf "$PWD/volume.sh" ~/.local/bin/volume.sh
```

Ensure `~/.local/bin` is included in `PATH`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Add that export to `~/.bashrc`, `~/.zshrc`, or another shell startup file if
needed.

## Usage

### Switch theme

Run:

```bash
toggle-theme.sh
```

The script toggles from the current mode stored in `/tmp/theme-mode`.
If the file does not exist, it starts from dark and switches to light.

The GTK helper can also be called directly:

```bash
toggle-gtk-theme.sh light
toggle-gtk-theme.sh dark
```

`toggle-theme.sh` expects these Waybar styles:

```text
~/.config/waybar/styles/waybar-style-light.css
~/.config/waybar/styles/waybar-style-dark.css
```

It copies the selected stylesheet to `~/.config/waybar/style.css`, sends
`SIGUSR2` to Waybar when it is running, and calls the GTK helper.

### Control volume

```bash
volume.sh up
volume.sh down
volume.sh mute
```

The script adjusts the default PipeWire audio sink and sends a notification
showing the resulting volume or muted state.

## Desktop integration

Example Waybar custom module entries:

```json
"custom/theme": {
  "exec": "cat /tmp/theme-mode.icon",
  "interval": 1,
  "on-click": "$HOME/.local/bin/toggle-theme.sh",
  "format": "{}"
}
```

```json
"custom/volume": {
  "exec": "wpctl get-volume @DEFAULT_AUDIO_SINK@",
  "on-click": "$HOME/.local/bin/volume.sh mute",
  "on-scroll-up": "$HOME/.local/bin/volume.sh up",
  "on-scroll-down": "$HOME/.local/bin/volume.sh down",
  "interval": 1
}
```

Key binding examples for a Hyprland or similar desktop:

```text
bind = , XF86AudioRaiseVolume, exec, $HOME/.local/bin/volume.sh up
bind = , XF86AudioLowerVolume, exec, $HOME/.local/bin/volume.sh down
bind = , XF86AudioMute, exec, $HOME/.local/bin/volume.sh mute
bind = $mainMod, T, exec, $HOME/.local/bin/toggle-theme.sh
```

Adapt bindings and module configuration to the window manager or bar in use.

## Configuration layout

The theme helper reads and writes the following locations:

| Path | Purpose |
| --- | --- |
| `~/.config/gtk-3.0/settings.ini` | GTK 3 theme and dark-theme preference |
| `~/.config/gtk-4.0/settings.ini` | GTK 4 theme and dark-theme preference |
| `~/.config/gtk-3.0/gtk.light.css` | GTK 3 light stylesheet source |
| `~/.config/gtk-3.0/gtk.dark.css` | GTK 3 dark stylesheet source |
| `~/.config/gtk-4.0/gtk.light.css` | GTK 4 light stylesheet source |
| `~/.config/wofi/style-light.css` | Wofi light stylesheet source |
| `~/.config/wofi/style-dark.css` | Wofi dark stylesheet source |

The script copies the corresponding source stylesheets into the active GTK
and Wofi locations and updates GNOME color-scheme settings with `gsettings`.

## Troubleshooting

### A theme stylesheet is not found

Check that both Waybar styles exist:

```bash
ls ~/.config/waybar/styles/waybar-style-{light,dark}.css
```

### Waybar does not reload

Verify that Waybar is running and reloadable:

```bash
pgrep waybar
pkill -SIGUSR2 waybar
```

### GTK settings are not changed

Confirm that the GTK configuration files exist and contain `gtk-theme-name`
and `gtk-application-prefer-dark-theme` entries:

```bash
cat ~/.config/gtk-3.0/settings.ini
cat ~/.config/gtk-4.0/settings.ini
```

### Volume notifications do not appear

Test the notification command and default sink manually:

```bash
notify-send "Test notification"
wpctl get-volume @DEFAULT_AUDIO_SINK@
```

If `notify-send` reports a missing display or notification service, start a
notification daemon or install one supported by the desktop.

## Repository structure

```text
.
├── LICENSE
├── README.md
├── toggle-gtk-theme.sh
├── toggle-theme.sh
└── volume.sh
```

## Contributing

Contributions are welcome. When changing a script:

1. Preserve executable behavior and keep Bash dependencies minimal.
2. Use `"$VARIABLE"` quoting for paths and arguments.
3. Fail clearly when required configuration files are missing.
4. Test the script on the desktop environment it integrates with.

Suggested workflow:

```bash
git checkout -b feature/script-update
# Edit and test the script
git add README.md toggle-theme.sh toggle-gtk-theme.sh volume.sh
git commit -m "Improve desktop utility script"
git push origin feature/script-update
```

Open a pull request with:

- The problem or workflow it improves
- Required desktop packages or configuration
- Commands used for testing

## License

This project is available under the [MIT License](./LICENSE).

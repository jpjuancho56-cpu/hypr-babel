# <Hypr_Babel>

A lightweight, reactive Wayland clipboard translation and text-to-speech utility for **Hyprland**.

Built with Bash to integrate seamlessly with Hyprland keybindings and window rules—zero Node.js or Python runtime required.

## Features

- **Instant clipboard translation** directly from Wayland selection/clipboard
- **Text-to-speech (TTS)** support for quick pronunciation checks
- **Hyprland-native window rules** configured via the installer script
- **Self-contained shell scripts** with no external web app dependencies

## Structure

```text
.
├── install.sh
└── src/
    ├── hypr-translator.sh
    ├── hypr-translator-send.sh
    └── hypr-translator-wrapper.sh
```

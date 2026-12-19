# 🍎 Apple-UI looking Quickshell Status Bar & Control Center

A minimal, macOS-inspired frosted glass status bar and slide-down Control Center built with **Quickshell (QML)** for **Hyprland** on Arch Linux.

![Status Bar Preview](assets/bar-preview.png)
<p align="center">
  <img src="assets/control.png" alt="Control Center Active Preview" width="320" />
  &nbsp;&nbsp;
  <img src="assets/control2.png" alt="Control Center Offline Preview" width="320" />
</p>

## Features

* **Frosted Glass Status Bar (`modules/Bar.qml`)**
  * Interactive Hyprland workspace pills (`1–5`) with smooth width and accent animations
  * Centered live clock (`ddd d MMM  hh:mm AP`)
  * Compact right-hand status pill showing Wi-Fi, screen brightness level, audio/mute state, and battery percentage/charging indicator
* **Control Center (`modules/ControlCenter.qml`)**
  * Quick toggles for **Wi-Fi** (displaying active SSID) and **Bluetooth**
  * Interactive drag sliders for **Display Brightness** and **PipeWire Volume** (with quick mute toggle)
  * Power action row (**Lock**, **Sleep**, **Reboot**, **Power**)
  * Auto-dismisses on `Escape`, workspace switch, or window focus change
* **Centralized Theme & System Service (`Theme.qml`, `services/SystemState.qml`)**
  * Single-file color, radius, and typography tokens
  * Non-overlapping 2-second system polling for audio, brightness, multi-battery (`BAT0`/`BAT1`), Wi-Fi, and Bluetooth

## Install or update on Arch Linux

Paste the whole block into a Bash terminal **inside Hyprland** as your regular user. It updates your system, installs the required packages, and sets up the NetworkManager, Bluetooth, and PipeWire services.

The installer backs up any existing Quickshell configuration before replacing it. The project files are placed directly in `~/.config/quickshell/` (or under `$XDG_CONFIG_HOME` if set), and the bar starts immediately. Run the same block again to update it.

```bash
(
set -e

# Install dependencies
sudo pacman -Syu --needed git quickshell ttf-jetbrains-mono-nerd \
    brightnessctl pipewire pipewire-audio wireplumber networkmanager \
    bluez bluez-utils hyprlock

# Start required services
sudo systemctl enable --now NetworkManager.service bluetooth.service
systemctl --user start pipewire.service wireplumber.service

# Open the configuration directory
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}"
cd "${XDG_CONFIG_HOME:-$HOME/.config}"

# Set up Hyprlock if needed
mkdir -p hypr
if [ ! -e hypr/hyprlock.conf ] && [ ! -L hypr/hyprlock.conf ] &&
   [ ! -e "$HOME/.config/hypr/hyprlock.conf" ] &&
   [ ! -e /etc/xdg/hypr/hyprlock.conf ]; then
    cp /usr/share/hypr/hyprlock.conf hypr/
fi

# Clone the repository
download=$(mktemp -d quickshell-install.XXXXXX)
git clone --depth 1 https://github.com/senitheknath/quickshell-statusbar.git "$download"
test -f "$download/shell.qml"

# Stop and back up the old configuration
if [ -e quickshell ] || [ -L quickshell ]; then
    qs kill -p "$PWD/quickshell/shell.qml" || true
    mv -T quickshell "quickshell-backup-$(date +%s)"
fi

# Install and start the bar
mv -T "$download" quickshell
qs -d -p "$PWD/quickshell/shell.qml"
)
```

To launch the bar automatically on future logins, configure Hyprland to start `qs -d` once per session if you have no existing Quickshell launcher. Brightness control requires a backlight device supported by `brightnessctl`.

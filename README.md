# 🍎 Apple-UI looking Quickshell Status Bar & Control Center

A minimal, macOS-inspired frosted glass status bar and slide-down Control Center built with **Quickshell (QML)** for **Hyprland** on Arch Linux.

![Status Bar Preview](assets/bar-preview.png)
<p align="center">
  <img src="assets/2control.png" alt="Control Center Active Preview" width="600" />
</p>

## Features

- **Frosted Glass Status Bar (`modules/Bar.qml`)**
  - Interactive Hyprland workspace pills (`1–5`) with smooth width and accent animations
  - Centered live clock (`ddd d MMM  hh:mm AP`)
  - Compact right-hand status pill showing Wi-Fi, screen brightness level, audio/mute state, and battery percentage/charging indicator
- **Control Center (`modules/ControlCenter.qml`)**
  - Quick toggles for **Wi-Fi** (displaying active SSID) and **Bluetooth**
  - Interactive drag sliders for **Display Brightness** and **PipeWire Volume** (with quick mute toggle)
  - Power action row (**Lock**, **Sleep**, **Reboot**, **Power**)
  - Auto-dismisses on `Escape`, workspace switch, or window focus change
- **Centralized Theme & System Service (`Theme.qml`, `services/SystemState.qml`)**
  - Single-file color, radius, and typography tokens
  - Non-overlapping 2-second system polling for audio, brightness, multi-battery (`BAT0`/`BAT1`), Wi-Fi, and Bluetooth

## Install or update on Arch Linux

Open a terminal **inside Hyprland** and run these commands one by one (or paste the block). Pacman will ask for confirmation before installing packages.

```bash
# 1. Update Arch and install required packages
sudo pacman -Syu --needed git quickshell ttf-jetbrains-mono-nerd brightnessctl pipewire pipewire-audio wireplumber networkmanager bluez bluez-utils hyprlock

# 2. Turn on Wi-Fi and Bluetooth services
sudo systemctl enable --now NetworkManager bluetooth

# 3. Start audio services for your user
systemctl --user enable --now pipewire wireplumber

# 4. Back up an old Quickshell config (skip if you don't have one)
mv ~/.config/quickshell ~/.config/quickshell.backup

# 5. Download the status bar
git clone --depth 1 https://github.com/senitheknath/quickshell-statusbar.git ~/.config/quickshell

# 6. Start the bar
qs -d -p ~/.config/quickshell/shell.qml
```

### Auto-start with Hyprland

Add this line to `~/.config/hypr/hyprland.conf` so the bar opens automatically when you log in:

```ini
exec-once = qs -d -p ~/.config/quickshell/shell.qml
```

### Optional notes

- **Lock screen (`hyprlock`):** If you don't have `~/.config/hypr/hyprlock.conf` yet, copy the sample config with `mkdir -p ~/.config/hypr && cp /usr/share/hypr/hyprlock.conf ~/.config/hypr/hyprlock.conf`.
- **Updating later:** Stop Quickshell (`pkill qs` or `qs kill`), remove or back up `~/.config/quickshell`, and repeat steps 5–6.
- **Brightness slider:** Requires a laptop/display backlight device supported by `brightnessctl`.

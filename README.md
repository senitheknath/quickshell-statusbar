# Quickshell Hyprland Status Bar & Control Center

A minimal, macOS-inspired frosted glass status bar and slide-down Control Center built with **Quickshell (QML)** for **Hyprland** on Arch Linux.

### Status Bar
![Status Bar Preview](assets/bar-preview.png)

### Control Center
### Control Center
<p>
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

## Dependencies (Arch Linux)

Install Quickshell, a Nerd Font, and the CLI utilities used by `SystemState.qml` and `ControlCenter.qml`:

```bash
# Core shell & font
yay -S quickshell-git ttf-jetbrains-mono-nerd

# System control & status utilities
sudo pacman -S wireplumber brightnessctl networkmanager bluez-utils hyprlock

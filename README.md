# Quickshell Frosted Glass Bar & Control Center

A clean, modular, macOS-inspired status bar and interactive Control Center for **Hyprland**, built with **Quickshell** (QML). Designed around translucent dark surfaces (`#1c1c1e`), native Wayland layer blur, and zero-clutter typography.

![Preview](preview.png)

## Features

- **Frosted Glass Aesthetics:** Native Hyprland Wayland layer blur with translucent dark cards and subtle 1px inner borders.
- **Modular Architecture:** Single-responsibility QML components separated from singleton design tokens (`Theme.qml`) and system polling (`SystemState.qml`).
- **Top Status Bar:**
  - Interactive Hyprland workspace indicators
  - Active window title with smart eliding
  - Live Wi-Fi, PipeWire audio, battery percentage/charging state, and clock pill
- **Interactive Control Center:**
  - One-click Wi-Fi (`nmcli`) and Bluetooth (`bluetoothctl`) toggle cards
  - Drag sliders for display brightness (`brightnessctl`) and PipeWire volume (`wpctl`)
  - Quick session power actions (Lock, Sleep, Reboot, Power)

## Structure

```text
~/.config/quickshell/
├── shell.qml                 # Root entry point & window state
├── Theme.qml                 # Singleton design tokens (colors, radii, fonts)
├── qmldir                    # Root singleton registry
├── services/
│   ├── SystemState.qml       # Singleton polling & shell command bindings
│   └── qmldir                # Services singleton registry
└── modules/
    ├── Bar.qml               # Top floating frosted status bar
    └── ControlCenter.qml     # Dropdown macOS-style Control Center
```

## Dependencies

Ensure the following packages are installed on Arch Linux:

```bash
sudo pacman -S quickshell brightnessctl networkmanager bluez-utils pipewire wireplumber ttf-jetbrains-mono-nerd
```
*(Optional: `hyprlock` for the Lock button in the Control Center.)*

## Installation

1. **Clone the configuration into `~/.config/quickshell`:**
   ```bash
   git clone [https://github.com/yourusername/your-repo-name.git](https://github.com/yourusername/your-repo-name.git) ~/.config/quickshell
   ```

2. **Enable Wayland layer blur & autostart in Hyprland:**

   If using **`hyprland.lua`**:
   ```lua
   hl.exec_cmd("quickshell")

   hl.layer_rule("blur", "quickshell")
   hl.layer_rule("ignorezero", "quickshell")
   hl.layer_rule("ignorealpha 0.2", "quickshell")
   ```

   If using **`hyprland.conf`**:
   ```ini
   exec-once = quickshell

   layerrule = blur, quickshell
   layerrule = ignorezero, quickshell
   layerrule = ignorealpha 0.2, quickshell
   ```

3. **Launch or reload Quickshell:**
   ```bash
   pkill quickshell; quickshell &
   ```

## Customization

Edit `~/.config/quickshell/Theme.qml` to adjust glass opacity, accent colors, border radii, or fonts:

- `glassBg`: Base frosted surface tint and alpha (`Qt.rgba(0.11, 0.11, 0.12, 0.58)`)
- `accent`: Active toggle and slider highlight (`#0A84FF`)
- `fontFamily`: Default UI and icon font (`JetBrainsMono Nerd Font`)

## License

MIT

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    property int volume: 50
    property bool muted: false
    property int brightness: 70
    property int batteryPercent: 100
    property bool batteryCharging: false
    property bool wifiEnabled: true
    property string wifiSsid: "Offline"
    property bool bluetoothEnabled: false
    property bool caffeineActive: false

    // Poll system status every 2 seconds
    property Timer pollTimer: Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            if (!volProc.running) volProc.running = true
            if (!briProc.running) briProc.running = true
            if (!batProc.running) batProc.running = true
            if (!wifiProc.running) wifiProc.running = true
            if (!btProc.running) btProc.running = true
        }
    }

    // Volume (PipeWire wpctl)
    property Process volProc: Process {
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: data => {
                const match = data.match(/Volume:\s*([0-9.]+)/)
                if (match) root.volume = Math.round(parseFloat(match[1]) * 100)
                root.muted = data.includes("[MUTED]")
            }
        }
    }

    // Brightness (brightnessctl)
    property Process briProc: Process {
        command: ["sh", "-c", "brightnessctl -m | cut -d, -f4 | tr -d '%'"]
        stdout: SplitParser {
            onRead: data => {
                const val = parseInt(data.trim())
                if (!isNaN(val)) root.brightness = val
            }
        }
    }

    // Battery (ExpertBook BAT0/BAT1 auto-detect)
    property Process batProc: Process {
        command: ["sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -e \"$b/capacity\" ] && echo \"$(cat \"$b/capacity\") $(cat \"$b/status\")\"; done"]
        stdout: SplitParser {
            onRead: data => {
                const lines = data.trim().split("\n").filter(Boolean)
                if (lines.length > 0) {
                let sum = 0, count = 0, charging = false
                for (const line of lines) {
                const [cap, status] = line.trim().split(/\s+/)
                const n = parseInt(cap)
                if (!isNaN(n)) { sum += n; count++ }
                if (status === "Charging" || status === "Full") charging = true
                }
                if (count > 0) root.batteryPercent = Math.round(sum / count)
                root.batteryCharging = charging
                }
            }
        }
    }

    // Wi-Fi (NetworkManager)
    property Process wifiProc: Process {
        command: ["sh", "-c", "nmcli -t -f ACTIVE,SSID dev wifi | grep '^yes' | cut -d: -f2"]
        stdout: SplitParser {
            onRead: data => {
                const ssid = data.trim()
                root.wifiEnabled = ssid.length > 0
                root.wifiSsid = ssid.length > 0 ? ssid : "Disconnected"
            }
        }
    }

    // Actions
    function setVolume(val) {
        volume = Math.max(0, Math.min(100, val))
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", (volume / 100).toFixed(2)])
    }

    function toggleMute() {
        muted = !muted
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    }

    function setBrightness(val) {
        brightness = Math.max(5, Math.min(100, val))
        Quickshell.execDetached(["brightnessctl", "set", brightness + "%"])
    }

    function toggleWifi() {
        wifiEnabled = !wifiEnabled
        Quickshell.execDetached(["nmcli", "radio", "wifi", wifiEnabled ? "on" : "off"])
    }

    function toggleBluetooth() {
        bluetoothEnabled = !bluetoothEnabled
        Quickshell.execDetached(["bluetoothctl", "power", bluetoothEnabled ? "on" : "off"])
    }
}

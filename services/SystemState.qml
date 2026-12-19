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

    function pollAll() {
        if (!volProc.running) volProc.running = true
        if (!briProc.running) briProc.running = true
        if (!batProc.running) batProc.running = true
        if (!wifiProc.running) wifiProc.running = true
        if (!btProc.running) btProc.running = true
    }

    // Poll system status every 2 seconds
    property Timer pollTimer: Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: root.pollAll()
    }

    property Connections initConnection: Connections {
        target: root
        function onVolumeChanged() {}
    }

    // Trigger initial poll once the singleton object is constructed
    property var _init: Qt.callLater(() => root.pollAll())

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

    // Battery (dual-battery BAT0/BAT1 safe parsing)
    property Process batProc: Process {
        command: ["sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -e \"$b/capacity\" ] && echo \"$(cat \"$b/capacity\") $(cat \"$b/status\")\"; done"]
        stdout: SplitParser {
            onRead: data => {
                const lines = data.trim().split("\n").filter(Boolean)
                if (lines.length === 0) return
                let sum = 0
                let count = 0
                let charging = false
                for (const line of lines) {
                    const parts = line.trim().split(/\s+/)
                    const cap = parseInt(parts[0])
                    const status = parts[1] || ""
                    if (!isNaN(cap)) {
                        sum += cap
                        count++
                    }
                    if (status === "Charging" || status === "Full") {
                        charging = true
                    }
                }
                if (count > 0) root.batteryPercent = Math.round(sum / count)
                root.batteryCharging = charging
            }
        }
    }

    // Wi-Fi (separate radio state from active SSID)
    property Process wifiProc: Process {
        command: ["sh", "-c", "echo \"RADIO:$(nmcli radio wifi)\"; nmcli -t -f ACTIVE,SSID dev wifi | grep '^yes' | head -n1 | cut -d: -f2"]
        stdout: SplitParser {
            onRead: data => {
                const text = data.trim()
                if (text.startsWith("RADIO:")) {
                    root.wifiEnabled = text.slice(6) === "enabled"
                    if (!root.wifiEnabled) root.wifiSsid = "Offline"
                } else if (text.length > 0) {
                    root.wifiSsid = text
                } else if (root.wifiEnabled) {
                    root.wifiSsid = "Disconnected"
                }
            }
        }
    }

    // Bluetooth (bluetoothctl power state)
    property Process btProc: Process {
        command: ["sh", "-c", "bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2}'"]
        stdout: SplitParser {
            onRead: data => {
                const state = data.trim()
                if (state === "yes") root.bluetoothEnabled = true
                else if (state === "no") root.bluetoothEnabled = false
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

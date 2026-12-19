import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "../services"

PanelWindow {
    id: ccWindow
    property bool isOpen: false
    signal closeRequested()

    visible: isOpen
    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.barHeight + 16
        right: 12
    }
    implicitWidth: 310
    implicitHeight: mainCol.implicitHeight + 28
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Shortcut {
        sequence: "Escape"
        enabled: ccWindow.isOpen
        onActivated: ccWindow.closeRequested()
    }

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Theme.glassBg
        border.width: 1
        border.color: Theme.glassBorder

        ColumnLayout {
            id: mainCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 14
            }
            spacing: 12

            // 1. Connectivity Grid (Wi-Fi & Bluetooth)
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                // Wi-Fi Card
                Rectangle {
                    Layout.fillWidth: true
                    height: 54
                    radius: Theme.radiusCard
                    color: SystemState.wifiEnabled ? Theme.accent : Theme.cardBg
                    border.width: 1
                    border.color: Theme.glassBorder

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Text {
                            text: SystemState.wifiEnabled ? "󰤨" : "󰤭"
                            color: "#FFFFFF"
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: "Wi-Fi"
                                color: "#FFFFFF"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                            }
                            Text {
                                text: SystemState.wifiSsid
                                color: SystemState.wifiEnabled ? "#E5E5EA" : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: SystemState.toggleWifi()
                    }
                }

                // Bluetooth Card
                Rectangle {
                    Layout.fillWidth: true
                    height: 54
                    radius: Theme.radiusCard
                    color: SystemState.bluetoothEnabled ? Theme.accent : Theme.cardBg
                    border.width: 1
                    border.color: Theme.glassBorder

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Text {
                            text: "󰂯"
                            color: "#FFFFFF"
                            font.family: Theme.fontFamily
                            font.pixelSize: 18
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                text: "Bluetooth"
                                color: "#FFFFFF"
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: true
                            }
                            Text {
                                text: SystemState.bluetoothEnabled ? "On" : "Off"
                                color: SystemState.bluetoothEnabled ? "#E5E5EA" : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: 10
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: SystemState.toggleBluetooth()
                    }
                }
            }

            // 2. Display Brightness Slider Card
            Rectangle {
                Layout.fillWidth: true
                height: 54
                radius: Theme.radiusCard
                color: Theme.cardBg
                border.width: 1
                border.color: Theme.glassBorder

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "󰃠  Display"
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: SystemState.brightness + "%"
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    Rectangle {
                        id: briTrack
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Qt.rgba(1, 1, 1, 0.12)

                        Rectangle {
                            width: briTrack.width * (SystemState.brightness / 100)
                            height: parent.height
                            radius: 4
                            color: "#FFFFFF"
                        }

                        MouseArea {
                            anchors.fill: parent
                            function applyBrightness(x) {
                                if (width <= 0) return
                                const pct = Math.max(0, Math.min(1, x / width))
                                SystemState.setBrightness(Math.round(pct * 100))
                            }
                            onPressed: mouse => applyBrightness(mouse.x)
                            onPositionChanged: mouse => {
                                if (pressed) applyBrightness(mouse.x)
                            }
                        }
                    }
                }
            }

            // 3. Sound Volume Slider Card
            Rectangle {
                Layout.fillWidth: true
                height: 54
                radius: Theme.radiusCard
                color: Theme.cardBg
                border.width: 1
                border.color: Theme.glassBorder

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Rectangle {
                            implicitWidth: muteLabel.implicitWidth + 8
                            implicitHeight: muteLabel.implicitHeight + 4
                            radius: 6
                            color: muteArea.containsMouse ? Theme.cardHover : "transparent"

                            Text {
                                id: muteLabel
                                anchors.centerIn: parent
                                text: (SystemState.muted ? "󰖁" : "󰕾") + "  Sound"
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                            }
                            MouseArea {
                                id: muteArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: SystemState.toggleMute()
                            }
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: SystemState.muted ? "Muted" : SystemState.volume + "%"
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    Rectangle {
                        id: volTrack
                        Layout.fillWidth: true
                        height: 8
                        radius: 4
                        color: Qt.rgba(1, 1, 1, 0.12)

                        Rectangle {
                            width: volTrack.width * (SystemState.muted ? 0 : (SystemState.volume / 100))
                            height: parent.height
                            radius: 4
                            color: Theme.accent
                        }

                        MouseArea {
                            anchors.fill: parent
                            function applyVolume(x) {
                                if (width <= 0) return
                                const pct = Math.max(0, Math.min(1, x / width))
                                SystemState.setVolume(Math.round(pct * 100))
                            }
                            onPressed: mouse => applyVolume(mouse.x)
                            onPositionChanged: mouse => {
                                if (pressed) applyVolume(mouse.x)
                            }
                        }
                    }
                }
            }

            // 4. Bottom Quick Power Row
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { icon: "󰌾", label: "Lock", cmd: ["hyprlock"] },
                        { icon: "󰒲", label: "Sleep", cmd: ["systemctl", "suspend"] },
                        { icon: "󰜉", label: "Reboot", cmd: ["systemctl", "reboot"] },
                        { icon: "󰐥", label: "Power", cmd: ["systemctl", "poweroff"] }
                    ]
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        height: 34
                        radius: 10
                        color: btnMouse.containsMouse ? Theme.cardHover : Theme.cardBg
                        border.width: 1
                        border.color: Theme.glassBorder

                        Text {
                            anchors.centerIn: parent
                            text: modelData.icon + " " + modelData.label
                            color: modelData.label === "Power" ? Theme.danger : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: btnMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                ccWindow.closeRequested()
                                Quickshell.execDetached(modelData.cmd)
                            }
                        }
                    }
                }
            }
        }
    }
}

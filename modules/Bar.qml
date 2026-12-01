import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import ".."
import "../services"

PanelWindow {
    id: barWindow
    signal toggleControlCenter()
    property bool ccOpen: false

    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: 8
        left: 12
        right: 12
    }
    implicitHeight: Theme.barHeight
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusBar
        color: Theme.glassBg
        border.width: 1
        border.color: Theme.glassBorder

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 8
            spacing: 12

            // Left: Minimal Workspace Dots/Numbers
            Row {
                spacing: 6
                Repeater {
                    model: 5
                    delegate: Rectangle {
                        property int wsId: index + 1
                        property bool isActive: Hyprland.focusedMonitor?.activeWorkspace?.id === wsId
                        width: isActive ? 22 : 16
                        height: 18
                        radius: 6
                        color: isActive ? Theme.accent : Theme.cardBg

                        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 150 } }

                        Text {
                            anchors.centerIn: parent
                            text: wsId
                            color: isActive ? "#FFFFFF" : Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: isActive
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: Hyprland.dispatch("workspace " + wsId)
                        }
                    }
                }
            }

            // Center: Active Window Title
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: Hyprland.focusedWindow?.title || "Desktop"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 12
            }

            // Right: Status Pill + Clock (Triggers Control Center)
            Rectangle {
                id: statusPill
                implicitWidth: statusRow.implicitWidth + 18
                implicitHeight: 24
                radius: 8
                color: ccOpen ? Theme.cardHover : (pillMouse.containsMouse ? Theme.cardHover : "transparent")

                Row {
                    id: statusRow
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        text: SystemState.wifiEnabled ? "󰤨" : "󰤭"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }

                    Text {
                        text: SystemState.muted ? "󰖁" : "󰕾"
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 13
                    }

                    Text {
                        text: (SystemState.batteryCharging ? "󰂄 " : "󰁹 ") + SystemState.batteryPercent + "%"
                        color: SystemState.batteryPercent <= 20 && !SystemState.batteryCharging ? Theme.danger : Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }

                    Text {
                        id: clockText
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        text: Qt.formatDateTime(new Date(), "ddd hh:mm AP")

                        Timer {
                            interval: 10000
                            running: true
                            repeat: true
                            onTriggered: clockText.text = Qt.formatDateTime(new Date(), "ddd hh:mm AP")
                        }
                    }
                }

                MouseArea {
                    id: pillMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: barWindow.toggleControlCenter()
                }
            }
        }
    }
}

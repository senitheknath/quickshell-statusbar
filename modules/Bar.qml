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

        Item {
            anchors.fill: parent

            // Left: Minimal Workspace Dots/Numbers
            Row {
                anchors {
                    left: parent.left
                    leftMargin: 12
                    verticalCenter: parent.verticalCenter
                }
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

            // Center: Clock
            Text {
                id: clockText
                anchors.centerIn: parent
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
                text: Qt.formatDateTime(clockTimer.now, "ddd d MMM  hh:mm AP")

                Timer {
                    id: clockTimer
                    property date now: new Date()
                    interval: 1000
                    running: true
                    repeat: true
                    triggeredOnStart: true
                    onTriggered: now = new Date()
                }
            }

            // Right: Status Pill (Triggers Control Center)
            Rectangle {
                id: statusPill
                anchors {
                    right: parent.right
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
                implicitWidth: statusRow.implicitWidth + 20
                implicitHeight: 24
                radius: 10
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

                    // Brightness Indicator
                    Text {
                        text: {
                            if (SystemState.brightness > 66) return "󰃠"      // High brightness
                            else if (SystemState.brightness > 33) return "󰃟" // Medium brightness
                            else return "󰃞"                                  // Low brightness
                        }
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
                        font.pixelSize: 12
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

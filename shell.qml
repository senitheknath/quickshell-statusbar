import QtQuick
import Quickshell
import Quickshell.Hyprland
import "./modules"

ShellRoot {
    id: root
    property bool controlCenterOpen: false

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (!root.controlCenterOpen) return
            if (event.name === "workspace" || event.name === "focusedmon" || event.name === "activewindow") {
                root.controlCenterOpen = false
            }
        }
    }

    Bar {
        ccOpen: root.controlCenterOpen
        onToggleControlCenter: root.controlCenterOpen = !root.controlCenterOpen
    }

    ControlCenter {
        isOpen: root.controlCenterOpen
        onCloseRequested: root.controlCenterOpen = false
    }
}

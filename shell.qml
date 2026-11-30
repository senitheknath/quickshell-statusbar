import QtQuick
import Quickshell
import "./modules"

ShellRoot {
    id: root
    property bool controlCenterOpen: false

    Bar {
        ccOpen: root.controlCenterOpen
        onToggleControlCenter: root.controlCenterOpen = !root.controlCenterOpen
    }

    ControlCenter {
        isOpen: root.controlCenterOpen
        onCloseRequested: root.controlCenterOpen = false
    }
}

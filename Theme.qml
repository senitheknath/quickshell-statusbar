pragma Singleton
import QtQuick

QtObject {
    // Frosted dark glass surfaces (#1c1c1e base matching your foot theme)
    readonly property color glassBg: Qt.rgba(0.11, 0.11, 0.12, 0.58)
    readonly property color cardBg: Qt.rgba(1.0, 1.0, 1.0, 0.08)
    readonly property color cardHover: Qt.rgba(1.0, 1.0, 1.0, 0.14)
    readonly property color glassBorder: Qt.rgba(1.0, 1.0, 1.0, 0.14)

    // Accents & Typography
    readonly property color accent: "#0A84FF"       // macOS Sonoma blue
    readonly property color textPrimary: "#F5F5F7"
    readonly property color textMuted: "#98989D"
    readonly property color danger: "#FF453A"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int barHeight: 32
    readonly property int radiusBar: 12
    readonly property int radiusCard: 14
}

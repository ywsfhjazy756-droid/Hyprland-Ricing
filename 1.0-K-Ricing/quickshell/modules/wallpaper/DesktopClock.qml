import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.services

// Optional desktop card with the block clock (Settings > Appearance).
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    WlrLayershell.namespace: "kricing-clock"
    WlrLayershell.layer: WlrLayer.Bottom
    anchors {
        top: true
        left: true
    }
    margins {
        top: 40
        left: 56
    }
    implicitWidth: 330
    implicitHeight: 160
    color: "transparent"

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Theme.frost
        border.width: 2
        border.color: Qt.rgba(1, 1, 1, 0.65)

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 30
            text: Qt.formatTime(clock.date, "HH:mm")
            font.family: "KRicing Blocks"
            font.pixelSize: 88
            color: Theme.ink
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 118
            text: clock.date.toLocaleDateString(Qt.locale("en_US"), "yyyy-MM-dd ddd")
            font.family: Theme.monoFont
            font.pixelSize: 14
            color: Theme.ink
        }
    }
}

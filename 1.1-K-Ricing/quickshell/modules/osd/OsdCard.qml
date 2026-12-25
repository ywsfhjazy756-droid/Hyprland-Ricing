import QtQuick
import qs.components
import qs.services

// Icon, "Volume: 75%", bar with a dotted rest and a big percentage.
Frame {
    id: root

    property string icon: ""
    property string label: ""
    property real value: -1 // < 0 hides the bar

    width: 404
    height: 64
    border.width: 1.5
    border.color: Qt.hsla(Theme.hue, Theme.tint, 0.88, 0.45)

    Icon {
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        width: 26
        text: root.icon
        size: 24
    }
    Label {
        x: 58
        y: root.value < 0 ? (root.height - height) / 2 : 12
        mono: true
        text: root.label
        font.pixelSize: 13
    }
    Item {
        visible: root.value >= 0
        x: 58
        y: 38
        width: root.width - 58 - 62
        height: 9

        Row { // dotted remainder
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Repeater {
                model: Math.floor((root.width - 58 - 62) / 6)

                Rectangle {
                    width: 2
                    height: 2
                    radius: 1
                    color: Theme.textDim
                }
            }
        }
        Rectangle {
            width: Math.max(height, parent.width * Math.min(1, root.value))
            height: parent.height
            radius: height / 2
            color: Theme.accent
            visible: root.value > 0

            Behavior on width {
                NumberAnimation {
                    duration: 90
                }
            }
        }
    }
    Label {
        visible: root.value >= 0
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 32
        mono: true
        text: Math.round(root.value * 100) + "%"
        font.pixelSize: 14
        font.weight: Font.Bold
    }
}

import QtQuick
import qs.services

// One floating block of the top bar.
Rectangle {
    id: root

    default property alias content: row.data
    property alias spacing: row.spacing
    property int padding: 10
    property alias hovered: mouse.containsMouse
    signal clicked

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: 28
    radius: 8
    color: Theme.bg
    border.width: 1
    border.color: mouse.containsMouse ? Theme.borderStrong : Theme.border

    Behavior on implicitWidth {
        NumberAnimation {
            duration: Config.options.animations ? 180 : 0
            easing.type: Easing.OutCubic
        }
    }
    Behavior on border.color {
        ColorAnimation {
            duration: 140
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 9
    }
}

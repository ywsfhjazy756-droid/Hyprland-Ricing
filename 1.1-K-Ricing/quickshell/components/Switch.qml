import QtQuick
import qs.services

// Pill toggle. It never changes `checked` itself: the owner does.
Rectangle {
    id: root

    property bool checked: false
    signal toggled

    implicitWidth: 31
    implicitHeight: 16
    radius: height / 2
    color: checked ? Theme.accent : Theme.surfaceActive

    Rectangle {
        width: parent.height - 4
        height: width
        radius: width / 2
        y: 2
        x: root.checked ? parent.width - width - 2 : 2
        color: root.checked ? Theme.onAccent : Theme.textDim

        Behavior on x {
            NumberAnimation {
                duration: 120
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}

import QtQuick
import qs.services

Rectangle {
    id: root

    property string icon: ""
    property int size: 14
    property color iconColor: Theme.text
    readonly property alias hovered: mouse.containsMouse
    signal clicked

    implicitWidth: size + 12
    implicitHeight: size + 10
    radius: 6
    color: mouse.containsMouse ? Theme.surfaceHover : "transparent"

    Icon {
        anchors.centerIn: parent
        text: root.icon
        size: root.size
        color: root.iconColor
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

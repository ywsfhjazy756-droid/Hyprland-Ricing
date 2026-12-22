import QtQuick
import qs.services

Rectangle {
    id: root

    property alias text: label.text
    property string icon: ""
    property bool highlighted: false
    signal clicked

    implicitWidth: Math.max(72, row.implicitWidth + 22)
    implicitHeight: 23
    radius: 5
    color: highlighted ? Theme.accent : mouse.containsMouse ? Theme.surfaceActive : Theme.surface

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Icon {
            visible: root.icon !== ""
            text: root.icon
            size: 12
            color: label.color
            anchors.verticalCenter: parent.verticalCenter
        }
        Label {
            id: label
            font.pixelSize: 11
            color: root.highlighted ? Theme.onAccent : Theme.text
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

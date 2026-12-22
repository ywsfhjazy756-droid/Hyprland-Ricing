import QtQuick
import qs.components
import qs.services

// Quick toggle. Left click toggles, right click opens its settings page.
Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    signal clicked
    signal more

    implicitHeight: 48
    radius: 8
    color: mouse.containsMouse ? Theme.surfaceHover : Theme.surface
    border.width: 1
    border.color: active ? Theme.borderStrong : "transparent"

    Row {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 6
        spacing: 8

        Icon {
            id: glyph
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            size: 15
            color: root.active ? Theme.text : Theme.textDim
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - glyph.width - parent.spacing
            spacing: 1

            Label {
                width: parent.width
                text: root.title
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
            Label {
                width: parent.width
                visible: root.subtitle !== ""
                text: root.subtitle
                dim: true
                font.pixelSize: 9
            }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => event.button === Qt.RightButton ? root.more() : root.clicked()
    }
}

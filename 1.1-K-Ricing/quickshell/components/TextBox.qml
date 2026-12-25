import QtQuick
import qs.services

// Single-line input with a placeholder.
Rectangle {
    id: root

    property alias text: input.text
    property alias input: input
    property string placeholder: ""
    property string icon: ""
    property bool secret: false
    signal accepted(string value)

    implicitWidth: 160
    implicitHeight: 23
    radius: 5
    color: Theme.surface
    border.width: 1
    border.color: input.activeFocus ? Theme.borderStrong : Theme.border

    Icon {
        id: glyph
        visible: root.icon !== ""
        x: 7
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        size: 11
        color: Theme.textDim
    }
    TextInput {
        id: input
        anchors.left: parent.left
        anchors.leftMargin: root.icon !== "" ? 24 : 8
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.text
        selectionColor: Theme.surfaceActive
        font.family: Theme.uiFont
        font.pixelSize: 11
        echoMode: root.secret ? TextInput.Password : TextInput.Normal
        clip: true
        onAccepted: root.accepted(text)
    }
    Text {
        visible: input.text === "" && !input.activeFocus
        anchors.left: input.left
        anchors.verticalCenter: parent.verticalCenter
        text: root.placeholder
        color: Theme.textFaint
        font: input.font
    }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onPressed: mouse => {
            input.forceActiveFocus();
            mouse.accepted = false;
        }
    }
}

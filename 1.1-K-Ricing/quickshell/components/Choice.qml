import QtQuick
import qs.services

// "Output    Intel HD Audio ⌄": click to expand the list in place.
Column {
    id: root

    property string label: ""
    property var options: []     // [{ text, value }]
    property var current: null   // selected value
    signal chosen(var value)
    property bool open: false

    spacing: 2

    Item {
        width: root.width
        height: 20

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            font.pixelSize: 11
        }
        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, root.width * 0.62)
                text: {
                    const found = root.options.find(o => o.value === root.current);
                    return found ? found.text : "—";
                }
                font.pixelSize: 11
            }
            Icon {
                text: Icons.chevronDown
                size: 11
                rotation: root.open ? 180 : 0
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.open = !root.open
        }
    }

    Repeater {
        model: root.open ? root.options : []

        Rectangle {
            required property var modelData
            width: root.width
            height: 22
            radius: 5
            color: hover.containsMouse ? Theme.surfaceActive : Theme.surface

            Label {
                x: 10
                width: parent.width - 34
                anchors.verticalCenter: parent.verticalCenter
                text: parent.modelData.text
                font.pixelSize: 11
            }
            Icon {
                visible: parent.modelData.value === root.current
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.check
                size: 11
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.open = false;
                    root.chosen(parent.modelData.value);
                }
            }
        }
    }
}

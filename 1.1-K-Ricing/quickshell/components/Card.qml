import QtQuick
import qs.services

// Rounded group box used inside panels.
Rectangle {
    default property alias content: column.data
    property alias spacing: column.spacing
    property int padding: 10

    implicitHeight: column.implicitHeight + padding * 2
    radius: 8
    color: Theme.surface

    Column {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: parent.padding
        spacing: 8
    }
}

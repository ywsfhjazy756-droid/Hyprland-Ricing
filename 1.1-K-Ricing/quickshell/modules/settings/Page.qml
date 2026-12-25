import QtQuick
import qs.components
import qs.services

// Scrollable settings page with a heading.
Flickable {
    id: root

    property string title: ""
    default property alias content: column.data

    contentWidth: width
    contentHeight: column.implicitHeight + 24
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Column {
        id: column
        x: 14
        y: 9
        width: root.width - 28
        spacing: 9

        Label {
            text: root.title
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
    }

    Rectangle { // thin scroll indicator
        parent: root
        visible: root.contentHeight > root.height
        anchors.right: parent.right
        anchors.rightMargin: 3
        width: 3
        radius: 2
        color: Theme.surfaceActive
        height: root.height * root.height / Math.max(1, root.contentHeight)
        y: root.contentY / Math.max(1, root.contentHeight) * root.height
    }
}

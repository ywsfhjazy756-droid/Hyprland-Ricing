import QtQuick
import qs.components
import qs.services

// Bold heading, a hairline, then the content.
Column {
    id: root

    property string title: ""
    default property alias content: body.data

    spacing: 4

    Label {
        visible: root.title !== ""
        text: root.title
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
    Rectangle {
        visible: root.title !== ""
        width: root.width
        height: 1
        color: Theme.border
    }
    Column {
        id: body
        width: root.width
        spacing: 3
    }
}

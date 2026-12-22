import QtQuick
import qs.components
import qs.services

// Label on the left, any control on the right.
Item {
    id: root

    property string label: ""
    property string hint: ""
    default property alias control: holder.data

    height: Math.max(hint !== "" ? 30 : 19, holder.childrenRect.height)

    Column {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - holder.width - 10

        Label {
            width: parent.width
            text: root.label
            font.pixelSize: 11
        }
        Label {
            width: parent.width
            visible: root.hint !== ""
            text: root.hint
            dim: true
            font.pixelSize: 9
        }
    }
    Item {
        id: holder
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }
}

import QtQuick
import qs.components
import qs.services

// Notification picture, falling back to the app's first letter.
Item {
    id: root

    property string source: ""
    property string name: ""
    property int size: 20

    width: size
    height: size

    Image {
        id: picture
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        fillMode: Image.PreserveAspectFit
        asynchronous: true
        visible: status === Image.Ready
    }
    Rectangle {
        anchors.fill: parent
        radius: root.size / 4
        color: Theme.surfaceActive
        visible: picture.status !== Image.Ready

        Label {
            anchors.centerIn: parent
            text: root.name.charAt(0).toUpperCase()
            font.pixelSize: root.size * 0.55
            font.weight: Font.Bold
        }
    }
}

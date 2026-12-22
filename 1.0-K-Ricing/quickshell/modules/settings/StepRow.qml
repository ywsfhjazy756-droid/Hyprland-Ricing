import QtQuick
import qs.components
import qs.services

// Number with - and + buttons. 0 can be shown as "Never".
SettingRow {
    id: root

    property int value: 0
    property int from: 0
    property int to: 100
    property int step: 1
    property string suffix: ""
    property string zeroText: ""
    signal changed(int value)

    Row {
        spacing: 6

        Button {
            text: "−"
            implicitWidth: 24
            onClicked: root.changed(Math.max(root.from, root.value - root.step))
        }
        Label {
            width: 62
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: root.value === 0 && root.zeroText !== "" ? root.zeroText : root.value + root.suffix
            font.pixelSize: 11
        }
        Button {
            text: "+"
            implicitWidth: 24
            onClicked: root.changed(Math.min(root.to, root.value + root.step))
        }
    }
}

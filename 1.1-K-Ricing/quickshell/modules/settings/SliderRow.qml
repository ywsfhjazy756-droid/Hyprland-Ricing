import QtQuick
import qs.components

// "Master Volume (75%)   [icon] ────●──"
SettingRow {
    id: root

    property string icon: ""
    property real value: 0
    signal moved(real value)
    signal iconClicked

    Row {
        spacing: 8

        IconButton {
            anchors.verticalCenter: parent.verticalCenter
            icon: root.icon
            size: 13
            implicitHeight: 19
            onClicked: root.iconClicked()
        }
        Slider {
            anchors.verticalCenter: parent.verticalCenter
            width: 180
            value: root.value
            onMoved: v => root.moved(v)
        }
    }
}

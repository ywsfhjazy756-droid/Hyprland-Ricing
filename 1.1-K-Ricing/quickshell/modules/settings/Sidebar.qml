import QtQuick
import qs.components
import qs.services

Item {
    id: root

    readonly property var entries: [
        { id: "network", label: "Wi-Fi & Network", icon: Icons.wifi },
        { id: "bluetooth", label: "Bluetooth", icon: Icons.bluetooth },
        { id: "display", label: "Display & Brightness", icon: Icons.monitor },
        { id: "audio", label: "Audio & Volume", icon: Icons.volumeHigh },
        { id: "power", label: "Power & Battery", icon: Icons.batteryLevels[3] },
        { id: "appearance", label: "Hyprland & Appearance", icon: Icons.brush },
        { id: "keyboard", label: "Keyboard & Shortcuts", icon: Icons.keyboard },
        { id: "storage", label: "Storage" + (SysInfo.disk ? " (" + SysInfo.disk + ")" : ""), icon: Icons.harddisk },
        { id: "apps", label: "Apps & Startup", icon: Icons.apps },
        { id: "about", label: "About System", icon: Icons.info }
    ]

    Column {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 8
        y: 8
        spacing: 3

        Rectangle {
            width: parent.width
            height: 66
            radius: 6
            color: Panels.settingsPage === "system" ? Theme.surfaceHover
                : systemHover.containsMouse ? Theme.surface : "transparent"

            Icon {
                x: 8
                y: 7
                text: Icons.chip
                size: 14
            }
            Column {
                x: 31
                y: 7
                spacing: 1

                Label {
                    text: "System"
                    font.pixelSize: 11
                }
                Repeater {
                    model: ["CPU, Memory", "Host", "OS details"]

                    Label {
                        required property string modelData
                        text: modelData
                        dim: true
                        font.pixelSize: 10
                    }
                }
            }
            MouseArea {
                id: systemHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Panels.settingsPage = "system"
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.border
        }

        Repeater {
            model: root.entries

            Rectangle {
                id: entry

                required property var modelData
                readonly property bool current: Panels.settingsPage === modelData.id
                width: parent.width
                height: 26
                radius: 5
                color: current ? Theme.accent : hover.containsMouse ? Theme.surface : "transparent"

                Icon {
                    x: 9
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.icon
                    size: 13
                    color: entry.current ? Theme.onAccent : Theme.text
                }
                Label {
                    x: 32
                    width: parent.width - x - 4
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.label
                    font.pixelSize: 11
                    color: entry.current ? Theme.onAccent : Theme.text
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Panels.settingsPage = entry.modelData.id
                }
            }
        }
    }
}

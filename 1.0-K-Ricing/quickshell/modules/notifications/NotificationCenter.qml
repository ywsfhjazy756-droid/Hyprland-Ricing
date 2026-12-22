import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services

// Drops from the bell: notification history.
PanelWindow {
    id: panel

    WlrLayershell.namespace: "kricing-notifications"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    anchors {
        top: true
        left: true
    }
    margins {
        top: 4
        left: 8
    }
    implicitWidth: 300
    implicitHeight: Math.min(440, header.height + Math.max(list.contentHeight, empty.visible ? 60 : 0) + 30)
    color: "transparent"

    Component.onCompleted: Qt.callLater(() => grab.active = true)

    HyprlandFocusGrab {
        id: grab
        windows: [panel].concat(Panels.barWindows)
        onCleared: Panels.close()
    }

    Frame {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()

        Item {
            id: header
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            height: 22

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                IconButton {
                    visible: Notifs.history.count > 0
                    icon: Icons.trash
                    size: 12
                    iconColor: Theme.textDim
                    onClicked: Notifs.clearAll()
                }
                IconButton {
                    icon: Icons.close
                    size: 12
                    onClicked: Panels.close()
                }
            }
        }

        Label {
            id: empty
            visible: Notifs.history.count === 0
            anchors.top: header.bottom
            anchors.topMargin: 18
            anchors.horizontalCenter: parent.horizontalCenter
            text: "No notifications"
            dim: true
        }

        ListView {
            id: list
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: header.bottom
            anchors.bottom: parent.bottom
            anchors.topMargin: 6
            anchors.bottomMargin: 8
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: Notifs.history

            delegate: Item {
                id: item

                required property var model
                required property int index
                width: list.width
                height: column.implicitHeight + 15

                Rectangle {
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 4
                    radius: 8
                    color: hover.containsMouse ? Theme.surface : "transparent"
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        Notifs.activate(item.model.key);
                        Panels.close();
                    }
                }
                AppIcon {
                    id: glyph
                    x: 12
                    y: 9
                    size: 20
                    source: item.model.icon
                    name: item.model.app
                }
                Column {
                    id: column
                    x: 42
                    y: 7
                    width: parent.width - x - 14
                    spacing: 2

                    Label {
                        width: parent.width - 18 // room for the close button
                        text: item.model.app + " • " + (item.model.channel
                            ? item.model.channel + (item.model.server ? " - " + item.model.server : "")
                            : item.model.title)
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Label {
                        width: parent.width
                        text: item.model.channel ? item.model.title + ": " + item.model.body : item.model.body
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        font.pixelSize: 11
                        visible: text !== ""
                    }
                    Label {
                        text: Notifs.ago(item.model.time, Notifs.now)
                        dim: true
                        font.pixelSize: 9
                    }
                }
                IconButton {
                    visible: hover.containsMouse || hovered
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    y: 7
                    icon: Icons.close
                    size: 10
                    iconColor: Theme.textDim
                    onClicked: Notifs.dismiss(item.model.key)
                }
                Rectangle {
                    visible: item.index < Notifs.history.count - 1
                    x: 12
                    width: parent.width - 24
                    anchors.bottom: parent.bottom
                    height: 1
                    color: Theme.border
                }
            }
        }
    }
}

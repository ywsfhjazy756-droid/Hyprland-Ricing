import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services

// Toasts in the top right corner, under the status islands.
PanelWindow {
    id: panel

    WlrLayershell.namespace: "kricing-popups"
    WlrLayershell.layer: WlrLayer.Overlay
    anchors {
        top: true
        right: true
    }
    margins {
        top: 4
        right: 12
    }
    implicitWidth: 320
    implicitHeight: Math.max(1, list.contentHeight)
    color: "transparent"

    ListView {
        id: list
        anchors.fill: parent
        spacing: 8
        interactive: false
        model: Notifs.popups

        add: Transition {
            NumberAnimation {
                property: "x"
                from: 320
                to: 0
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
        displaced: Transition {
            NumberAnimation {
                property: "y"
                duration: 150
            }
        }

        delegate: Frame {
            id: toast

            required property var model
            width: list.width
            height: Math.max(72, lines.implicitHeight + 22)

            Timer {
                id: expire
                interval: toast.model.timeout
                running: !hover.containsMouse && !close.hovered && !toast.model.critical
                onTriggered: Notifs.hidePopup(toast.model.key)
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                onClicked: event => event.button === Qt.MiddleButton
                    ? Notifs.dismiss(toast.model.key) : Notifs.activate(toast.model.key)
            }
            Rectangle { // icon tile with a dot, like the mockup
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                height: 34
                radius: 8
                color: Theme.surface

                AppIcon {
                    anchors.centerIn: parent
                    size: 24
                    source: toast.model.icon
                    name: toast.model.app
                }
                Rectangle {
                    x: parent.width - 6
                    y: -3
                    width: 9
                    height: 9
                    radius: 5
                    color: Theme.textDim
                    border.width: 1
                    border.color: Theme.bgSolid
                }
            }
            Column {
                id: lines
                x: 56
                y: 9
                width: parent.width - x - 30
                spacing: 2

                Row {
                    spacing: 5

                    AppIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 11
                        opacity: 0.6
                        source: toast.model.icon
                        name: toast.model.app
                    }
                    Label {
                        width: Math.min(implicitWidth, lines.width - 18)
                        text: toast.model.app + (toast.model.channel ? " • " + toast.model.channel : "")
                            + " • " + Notifs.ago(toast.model.time, Notifs.now)
                        dim: true
                        font.pixelSize: 10
                    }
                }
                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignLeft
                    text: toast.model.title
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                Label {
                    width: parent.width
                    visible: text !== ""
                    horizontalAlignment: Text.AlignLeft
                    text: toast.model.body
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    font.pixelSize: 11
                }
            }
            IconButton {
                id: close
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 22
                icon: Icons.close
                size: 11
                iconColor: Theme.textDim
                onClicked: Notifs.dismiss(toast.model.key)
            }
        }
    }
}

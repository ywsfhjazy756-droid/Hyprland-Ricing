import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.components
import qs.services

// SUPER+W: pick a picture from ~/Pictures/Wallpapers.
PanelWindow {
    id: panel

    WlrLayershell.namespace: "kricing-picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    implicitWidth: 760
    implicitHeight: 218
    color: "transparent"

    Component.onCompleted: {
        Wallpapers.refresh();
        Qt.callLater(() => grab.active = true);
    }

    HyprlandFocusGrab {
        id: grab
        windows: [panel]
        onCleared: Panels.close()
    }

    function apply(index: int) {
        if (index >= 0 && index < Wallpapers.files.length)
            Wallpapers.set(Wallpapers.files[index]);
    }

    Frame {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()
        Keys.onLeftPressed: list.decrementCurrentIndex()
        Keys.onRightPressed: list.incrementCurrentIndex()
        Keys.onReturnPressed: {
            panel.apply(list.currentIndex);
            Panels.close();
        }

        Label {
            x: 16
            y: 12
            text: "Wallpapers"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Label {
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 13
            text: "←/→ choose  •  Enter apply  •  Esc close  •  " + Wallpapers.files.length + " in ~/Pictures/Wallpapers"
            dim: true
            font.pixelSize: 10
        }

        ListView {
            id: list
            x: 14
            y: 40
            width: parent.width - 28
            height: 164
            orientation: ListView.Horizontal
            spacing: 10
            clip: true
            model: Wallpapers.files
            highlightMoveDuration: 160
            preferredHighlightBegin: width / 2 - 120
            preferredHighlightEnd: width / 2 + 120
            highlightRangeMode: ListView.ApplyRange
            currentIndex: Math.max(0, Wallpapers.files.indexOf(Wallpapers.current))

            delegate: Item {
                id: thumb

                required property string modelData
                required property int index
                width: 240
                height: list.height

                ClippingRectangle {
                    width: parent.width
                    height: 140
                    radius: 8
                    color: Theme.surface
                    border.width: thumb.ListView.isCurrentItem ? 2 : 1
                    border.color: thumb.ListView.isCurrentItem ? Theme.accent : Theme.border

                    Image {
                        anchors.fill: parent
                        source: Config.url(thumb.modelData)
                        sourceSize.width: 320
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Rectangle { // tick on the wallpaper in use
                        visible: thumb.modelData === Wallpapers.current
                        x: parent.width - 28
                        y: 8
                        width: 20
                        height: 20
                        radius: 10
                        color: Theme.accent

                        Icon {
                            anchors.centerIn: parent
                            text: Icons.check
                            color: Theme.onAccent
                            size: 12
                        }
                    }
                }
                Label {
                    y: 145
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Wallpapers.name(thumb.modelData)
                    dim: !thumb.ListView.isCurrentItem
                    font.pixelSize: 11
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        list.currentIndex = thumb.index;
                        panel.apply(thumb.index);
                    }
                }
            }
        }
    }
}

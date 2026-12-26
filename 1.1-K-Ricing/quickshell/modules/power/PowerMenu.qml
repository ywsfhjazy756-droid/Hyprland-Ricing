import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services

// Tap SUPER: a blurred full-screen menu. Arrows + Enter, a letter, or click.
PanelWindow {
    id: menu

    WlrLayershell.namespace: "kricing-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore // cover the bar too
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    property int selected: 0

    Component.onCompleted: grid.forceActiveFocus()
    readonly property var actions: [
        { key: Qt.Key_L, icon: Icons.lock, label: "Lock", run: () => Session.lock() },
        { key: Qt.Key_S, icon: Icons.power, label: "Shutdown", run: () => Session.poweroff() },
        { key: Qt.Key_U, icon: Icons.pause, label: "Suspend", run: () => Session.suspend() },
        { key: Qt.Key_R, icon: Icons.rewind, label: "Reboot", run: () => Session.reboot() },
        { key: Qt.Key_O, icon: Icons.logout, label: "Logout", run: () => Session.logout() },
        { key: Qt.Key_H, icon: Icons.hibernate, label: "Hibernate", run: () => Session.hibernate() }
    ]

    function activate(index: int) {
        const action = actions[index];
        Panels.close();
        action.run();
    }
    function move(dx: int, dy: int) {
        const column = (selected % 3 + dx + 3) % 3;
        const row = (Math.floor(selected / 3) + dy + 2) % 2;
        selected = row * 3 + column;
    }

    Rectangle {
        id: shade
        anchors.fill: parent
        color: Qt.hsla(Theme.hue, Theme.tint, 0.05, 0.5)
        opacity: 0

        NumberAnimation on opacity {
            from: 0
            to: 1
            duration: Config.options.animations ? 160 : 0
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Panels.close()
        }

        Column {
            anchors.centerIn: parent
            spacing: 16

        Grid {
            id: grid
            columns: 3
            spacing: 14
            focus: true
            scale: 1

            NumberAnimation on scale {
                from: 0.94
                to: 1
                duration: Config.options.animations ? 180 : 0
                easing.type: Easing.OutCubic
            }

            Keys.onPressed: event => {
                event.accepted = true;
                if (event.key === Qt.Key_Escape || event.key === Qt.Key_Q)
                    Panels.close();
                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                    menu.activate(menu.selected);
                else if (event.key === Qt.Key_Left)
                    menu.move(-1, 0);
                else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                    menu.move(1, 0);
                else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down)
                    menu.move(0, 1);
                else if (event.key === Qt.Key_A)
                    Panels.current = "apps";
                else {
                    const index = menu.actions.findIndex(action => action.key === event.key);
                    if (index >= 0)
                        menu.activate(index);
                    else
                        event.accepted = false;
                }
            }

            Repeater {
                model: menu.actions

                Rectangle {
                    id: tile

                    required property var modelData
                    required property int index
                    readonly property bool current: menu.selected === index

                    width: Math.min(300, Math.round(menu.width * 0.22))
                    height: Math.min(190, Math.round(menu.height * 0.25))
                    radius: 12
                    color: Qt.hsla(Theme.hue, Theme.tint, current ? 0.20 : 0.06, current ? 0.85 : 0.72)
                    border.width: 1
                    border.color: current ? Theme.borderStrong : "transparent"

                    Behavior on color {
                        ColorAnimation {
                            duration: 140
                        }
                    }

                    Column {
                        anchors.centerIn: parent
                        spacing: 22

                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.icon
                            size: 58
                            color: "white"
                            scale: tile.current ? 1.08 : 1

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 140
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: tile.modelData.label
                            font.pixelSize: 13
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: menu.selected = tile.index
                        onClicked: menu.activate(tile.index)
                    }
                }
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 340
            height: 44
            radius: 22
            color: pillMouse.containsMouse ? Theme.surfaceActive
                : Qt.hsla(Theme.hue, Theme.tint, 0.16, 0.85)
            border.width: 1
            border.color: Theme.borderStrong

            Row {
                anchors.centerIn: parent
                spacing: 10

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Icons.apps
                    size: 16
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Running apps"
                    font.pixelSize: 13
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "CPU \u00b7 RAM \u00b7 kill"
                    dim: true
                    font.pixelSize: 11
                }
            }

            MouseArea {
                id: pillMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Panels.current = "apps"
            }
        }
        }
    }
}

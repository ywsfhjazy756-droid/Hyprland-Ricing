import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services

// Top bar: [bell] [clock]      [workspaces]      [status] [CPU | RAM]
PanelWindow {
    id: bar

    required property var modelData
    screen: modelData

    WlrLayershell.namespace: "kricing-bar"
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: 6
        left: 12
        right: 12
    }
    implicitHeight: 28
    color: "transparent"

    Component.onCompleted: Panels.barWindows = Panels.barWindows.concat([bar])
    Component.onDestruction: Panels.barWindows = Panels.barWindows.filter(w => w !== bar)

    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery && battery.isPresent
    readonly property bool charging: hasBattery && (battery.state === UPowerDeviceState.Charging
        || battery.state === UPowerDeviceState.FullyCharged)
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var workspaceIds: {
        const ids = [1, 2, 3, 4];
        for (const w of Hyprland.workspaces.values)
            if (w.id > 0 && !ids.includes(w.id))
                ids.push(w.id);
        return ids.sort((a, b) => a - b);
    }
    readonly property var monitor: Hyprland.monitorFor(bar.screen)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // left
    Row {
        anchors.left: parent.left
        spacing: 12

        Island {
            padding: 9
            onClicked: Panels.toggle("notifications")

            Item {
                width: 12
                height: 16

                Icon {
                    anchors.centerIn: parent
                    text: Config.options.doNotDisturb ? Icons.bellOff : Icons.bell
                    size: 14
                }
                Rectangle { // unread dot
                    visible: Notifs.unread > 0
                    x: 8
                    width: 6
                    height: 6
                    radius: 3
                    color: Theme.accent
                    border.width: 1
                    border.color: Theme.bgSolid
                }
            }
        }

        Island {
            onClicked: Panels.toggle("notifications")

            Label {
                mono: true
                text: Qt.formatTime(clock.date, "HH:mm") + " | "
                    + clock.date.toLocaleDateString(Qt.locale("en_US"), "ddd, MMM d")
            }
        }
    }

    // center: one highlight pill slides between the workspace numbers
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        implicitWidth: wsRow.implicitWidth + 8
        implicitHeight: 28
        radius: 8
        color: Theme.bg
        border.width: 1
        border.color: Theme.border

        readonly property int currentIndex: {
            const ws = bar.monitor && bar.monitor.activeWorkspace ? bar.monitor.activeWorkspace
                : Hyprland.focusedWorkspace;
            const i = ws ? bar.workspaceIds.indexOf(ws.id) : -1;
            return Math.max(0, i);
        }

        Rectangle {
            y: 4
            width: 22
            height: 20
            radius: 5
            color: Theme.surfaceActive
            x: (parent.width - wsRow.implicitWidth) / 2 + parent.currentIndex * 25

            Behavior on x {
                NumberAnimation {
                    duration: Config.options.animations ? 220 : 0
                    easing.type: Easing.OutCubic
                }
            }
        }

        Row {
            id: wsRow
            anchors.centerIn: parent
            spacing: 3

            Repeater {
                model: bar.workspaceIds

                Rectangle {
                    id: slot

                    required property int modelData
                    readonly property var workspace: Hyprland.workspaces.values.find(w => w.id === modelData) || null
                    readonly property bool current: bar.monitor && bar.monitor.activeWorkspace
                        ? bar.monitor.activeWorkspace.id === modelData
                        : Hyprland.focusedWorkspace !== null && Hyprland.focusedWorkspace.id === modelData

                    width: 22
                    height: 20
                    radius: 5
                    color: "transparent"

                    Label {
                        anchors.centerIn: parent
                        mono: true
                        text: slot.modelData
                        color: slot.current ? Theme.text : slot.workspace ? Theme.textDim : Theme.textFaint

                        Behavior on color {
                            ColorAnimation {
                                duration: 140
                            }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (slot.workspace)
                                slot.workspace.activate();
                            else
                                Hyprland.dispatch("hl.dsp.focus({ workspace = " + slot.modelData + " })");
                        }
                        onWheel: wheel => Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + (wheel.angleDelta.y > 0 ? "e-1" : "e+1") + "\" })")
                    }
                }
            }
        }
    }

    // right
    Row {
        anchors.right: parent.right
        spacing: 12

        Island {
            onClicked: Panels.toggle("control")

            Label {
                visible: Session.arabic
                mono: true
                text: "AR"
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
            }
            Icon {
                text: Net.icon
                anchors.verticalCenter: parent.verticalCenter
            }
            Icon {
                text: !bar.adapter || !bar.adapter.enabled ? Icons.bluetoothOff
                    : bar.adapter.devices.values.some(d => d.connected) ? Icons.bluetoothOn : Icons.bluetooth
                anchors.verticalCenter: parent.verticalCenter
            }
            Row {
                visible: bar.hasBattery
                spacing: 5
                anchors.verticalCenter: parent.verticalCenter

                Icon {
                    visible: bar.charging
                    text: Icons.bolt
                    size: 11
                    anchors.verticalCenter: parent.verticalCenter
                }
                Icon {
                    text: Icons.batteryLevels[Math.min(4, Math.round((bar.hasBattery ? bar.battery.percentage : 0) * 4))]
                    color: bar.hasBattery && !bar.charging && bar.battery.percentage < 0.15 ? Theme.danger : Theme.text
                    anchors.verticalCenter: parent.verticalCenter
                }
                Label {
                    mono: true
                    text: Math.round((bar.hasBattery ? bar.battery.percentage : 0) * 100) + "%"
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Icon {
                text: Audio.muted ? Icons.volumeMute : Audio.volume > 0.5 ? Icons.volumeHigh
                    : Audio.volume > 0 ? Icons.volumeMedium : Icons.volumeLow
                anchors.verticalCenter: parent.verticalCenter

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    acceptedButtons: Qt.MiddleButton
                    onClicked: Audio.toggleMute()
                    onWheel: wheel => {
                        Audio.setVolume(Audio.volume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05));
                        Osd.show("volume");
                    }
                }
            }
        }

        Island {
            onClicked: Panels.openSettings("system")

            Label {
                mono: true
                text: "CPU " + Math.round(SysInfo.cpu * 100) + "% | RAM " + Math.round(SysInfo.mem * 100) + "%"
            }
        }
    }
}

import Quickshell
import Quickshell.Bluetooth
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services

// Drops from the status island: toggles, sliders, battery and power.
PanelWindow {
    id: panel

    WlrLayershell.namespace: "kricing-control"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
    anchors {
        top: true
        right: true
    }
    margins {
        top: 4
        right: 12
    }
    implicitWidth: 302
    implicitHeight: body.implicitHeight + 24
    color: "transparent"

    readonly property var battery: UPower.displayDevice
    readonly property var adapter: Bluetooth.defaultAdapter
    property string confirming: ""

    Component.onCompleted: {
        Brightness.refresh();
        Net.refreshDetails();
        Qt.callLater(() => grab.active = true);
    }

    HyprlandFocusGrab {
        id: grab
        windows: [panel].concat(Panels.barWindows)
        onCleared: Panels.close()
    }

    function batteryText(): string {
        const b = battery;
        if (!b || !b.isPresent)
            return "No battery (AC power)";
        const percent = Math.round(b.percentage * 100) + "%";
        const span = seconds => {
            const h = Math.floor(seconds / 3600);
            const m = Math.floor(seconds / 60) % 60;
            return (h ? h + "h " : "") + m + "m";
        };
        if (b.state === UPowerDeviceState.FullyCharged)
            return percent + " (Fully charged)";
        if (b.state === UPowerDeviceState.Charging)
            return percent + " (Charging" + (b.timeToFull > 0 ? " - " + span(b.timeToFull) + " to full)" : ")");
        return percent + " (Discharging" + (b.timeToEmpty > 0 ? " - " + span(b.timeToEmpty) + " remaining)" : ")");
    }

    function power(action: string) {
        // reboot / power off need a second click
        if ((action === "reboot" || action === "poweroff") && confirming !== action) {
            confirming = action;
            forget.restart();
            return;
        }
        Panels.close();
        if (action === "lock")
            Session.lock();
        else if (action === "sleep")
            Session.suspend();
        else if (action === "reboot")
            Session.reboot();
        else
            Session.poweroff();
    }

    Timer {
        id: forget
        interval: 3000
        onTriggered: panel.confirming = ""
    }

    Frame {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()

        Column {
            id: body
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 10

            Grid {
                columns: 2
                spacing: 8
                readonly property real cell: (body.width - spacing) / 2

                Tile {
                    width: parent.cell
                    icon: Net.enabled ? Icons.wifi : Icons.wifiOff
                    title: "Wi-Fi"
                    subtitle: Net.status
                    active: Net.enabled
                    onClicked: Net.toggle()
                    onMore: Panels.openSettings("network")
                }
                Tile {
                    width: parent.cell
                    icon: panel.adapter && panel.adapter.enabled ? Icons.bluetooth : Icons.bluetoothOff
                    title: "Bluetooth"
                    subtitle: {
                        if (!panel.adapter)
                            return "Not available";
                        if (!panel.adapter.enabled)
                            return "Disabled / Off";
                        const connected = panel.adapter.devices.values.filter(d => d.connected);
                        return connected.length ? connected[0].name : "Enabled / On";
                    }
                    active: panel.adapter !== null && panel.adapter.enabled
                    onClicked: {
                        if (panel.adapter)
                            panel.adapter.enabled = !panel.adapter.enabled;
                    }
                    onMore: Panels.openSettings("bluetooth")
                }
                Tile {
                    width: parent.cell
                    icon: Config.options.doNotDisturb ? Icons.bellOff : Icons.moon
                    title: "Do Not Disturb"
                    active: Config.options.doNotDisturb
                    onClicked: Config.options.doNotDisturb = !Config.options.doNotDisturb
                    onMore: Panels.toggle("notifications")
                }
                Tile {
                    width: parent.cell
                    icon: Icons.sun
                    title: "Night Light"
                    active: Config.options.nightLight
                    onClicked: Session.toggleNightLight()
                    onMore: Panels.openSettings("display")
                }
            }

            Card {
                width: parent.width

                Row {
                    width: parent.width
                    spacing: 10

                    IconButton {
                        id: speaker
                        anchors.verticalCenter: parent.verticalCenter
                        icon: Audio.muted ? Icons.volumeMute : Icons.volumeHigh
                        onClicked: Audio.toggleMute()
                    }
                    Slider {
                        width: parent.width - speaker.width - 34 - parent.spacing * 2
                        anchors.verticalCenter: parent.verticalCenter
                        value: Audio.volume
                        onMoved: value => Audio.setVolume(value)
                    }
                    Label {
                        width: 34
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: Math.round(Audio.volume * 100) + "%"
                        font.pixelSize: 11
                    }
                }
                Row {
                    width: parent.width
                    spacing: 10

                    IconButton {
                        id: lamp
                        anchors.verticalCenter: parent.verticalCenter
                        icon: Icons.brightness
                        onClicked: Panels.openSettings("display")
                    }
                    Slider {
                        width: parent.width - lamp.width - 34 - parent.spacing * 2
                        anchors.verticalCenter: parent.verticalCenter
                        value: Brightness.value
                        onMoved: value => Brightness.set(value)
                    }
                    Label {
                        width: 34
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignRight
                        text: Math.round(Brightness.value * 100) + "%"
                        font.pixelSize: 11
                    }
                }
            }

            Card {
                width: parent.width

                Row {
                    width: parent.width
                    spacing: 9

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Icons.batteryLevels[Math.min(4, Math.round((panel.battery ? panel.battery.percentage : 1) * 4))]
                    }
                    Label {
                        width: parent.width - 30
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.batteryText()
                        font.pixelSize: 11
                    }
                }
                Item {
                    width: parent.width
                    height: output.implicitHeight

                    Row {
                        id: output
                        width: parent.width
                        spacing: 9

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Icons.volumeHigh
                        }
                        Label {
                            width: parent.width - 30
                            anchors.verticalCenter: parent.verticalCenter
                            text: Audio.label(Audio.sink)
                            font.pixelSize: 11
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Panels.openSettings("audio")
                    }
                }
            }

            Card {
                width: parent.width
                padding: 6
                spacing: 4

                Row {
                    width: parent.width

                    Repeater {
                        model: [
                            { id: "lock", icon: Icons.lock },
                            { id: "sleep", icon: Icons.moon },
                            { id: "reboot", icon: Icons.restart },
                            { id: "poweroff", icon: Icons.power }
                        ]

                        Item {
                            required property var modelData
                            width: parent.width / 4
                            height: 28

                            IconButton {
                                anchors.centerIn: parent
                                width: 44
                                icon: parent.modelData.icon
                                size: 15
                                iconColor: panel.confirming === parent.modelData.id ? Theme.danger : Theme.text
                                onClicked: panel.power(parent.modelData.id)
                            }
                        }
                    }
                }
                Label {
                    visible: panel.confirming !== ""
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "Click again to " + (panel.confirming === "reboot" ? "restart" : "power off")
                    color: Theme.danger
                    font.pixelSize: 10
                }
            }
        }
    }
}

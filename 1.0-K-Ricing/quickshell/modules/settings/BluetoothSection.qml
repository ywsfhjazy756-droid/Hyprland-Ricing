import Quickshell
import Quickshell.Bluetooth
import QtQuick
import qs.components
import qs.services

// Switch, paired devices and "+ Add Device".
Column {
    id: root

    property bool adding: false
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: adapter ? adapter.devices.values : []
    readonly property var paired: devices.filter(d => d.paired || d.connected)
    readonly property var found: devices.filter(d => !d.paired && !d.connected && d.deviceName !== "")

    spacing: 3
    Component.onDestruction: if (adapter && adding) adapter.discovering = false

    function deviceIcon(device: var): string {
        const kind = device.icon || "";
        if (kind.includes("phone"))
            return Icons.phone;
        if (kind.includes("mouse"))
            return Icons.mouse;
        if (kind.includes("keyboard"))
            return Icons.keyboard;
        if (kind.includes("head") || kind.includes("audio"))
            return Icons.headphones;
        if (kind.includes("gaming") || kind.includes("joystick"))
            return Icons.controller;
        return Icons.bluetooth;
    }

    function search(on: bool) {
        adding = on;
        if (adapter) {
            if (on)
                adapter.enabled = true;
            adapter.discovering = on;
        }
    }

    SwitchRow {
        width: root.width
        label: root.adapter ? "Bluetooth: " + (root.adapter.enabled ? "Enabled" : "Disabled") : "No Bluetooth adapter"
        checked: root.adapter !== null && root.adapter.enabled
        onToggled: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
    }

    Label {
        text: "Paired Devices"
        font.pixelSize: 11
        font.weight: Font.DemiBold
        visible: root.paired.length > 0
    }

    Repeater {
        model: ScriptModel {
            values: root.paired
        }

        Item {
            id: row

            required property var modelData
            width: root.width
            height: 19

            Icon {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.deviceIcon(row.modelData)
                size: 13
            }
            Label {
                x: 32
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 200
                text: row.modelData.name
                    + (row.modelData.batteryAvailable ? "  " + Math.round(row.modelData.battery * 100) + "%" : "")
                font.pixelSize: 11
            }
            Label {
                id: state
                anchors.right: forget.visible ? forget.left : parent.right
                anchors.rightMargin: forget.visible ? 6 : 4
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.connected ? "Connected" : "Connect"
                dim: row.modelData.connected
                font.pixelSize: 10
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: row.modelData.connected ? row.modelData.disconnect() : row.modelData.connect()
            }
            IconButton {
                id: forget
                visible: hover.containsMouse || hovered
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                icon: Icons.trash
                size: 11
                onClicked: row.modelData.forget()
            }
        }
    }

    Item {
        width: root.width
        height: 19

        Row {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 11

            Icon {
                text: root.adding ? Icons.close : Icons.plus
                size: 13
            }
            Label {
                text: root.adding ? "Stop searching" : "Add Device"
                font.pixelSize: 11
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.search(!root.adding)
        }
    }

    Label {
        x: 32
        visible: root.adding
        text: root.found.length ? "Put the device in pairing mode, then click it:" : "Searching for devices…"
        dim: true
        font.pixelSize: 10
    }

    Repeater {
        model: ScriptModel {
            values: root.adding ? root.found : []
        }

        Item {
            id: candidate

            required property var modelData
            width: root.width
            height: 22

            Connections {
                target: candidate.modelData
                function onPairedChanged() {
                    if (candidate.modelData.paired) {
                        candidate.modelData.trusted = true;
                        candidate.modelData.connect();
                    }
                }
            }
            Icon {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.deviceIcon(candidate.modelData)
                size: 13
            }
            Label {
                x: 32
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 120
                text: candidate.modelData.name
                font.pixelSize: 11
            }
            Button {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 20
                text: candidate.modelData.pairing ? "Pairing…" : "Pair"
                onClicked: candidate.modelData.pair()
            }
        }
    }
}

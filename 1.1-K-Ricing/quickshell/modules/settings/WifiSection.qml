import Quickshell
import Quickshell.Networking
import QtQuick
import qs.components
import qs.services

// Switch, search, the connected network and the others.
Column {
    id: root

    property var selected: null     // network waiting for a password
    property string failed: ""
    readonly property var shown: Net.available.filter(n => n.name.toLowerCase().includes(search.text.toLowerCase())).slice(0, search.text ? 12 : 4)

    spacing: 5
    Component.onCompleted: {
        Net.scan(true);
        Net.refreshDetails();
    }
    Component.onDestruction: Net.scan(false)

    function connectTo(network: var) {
        failed = "";
        if (network.known || network.security === WifiSecurityType.Open) {
            selected = null;
            network.connect();
        } else {
            selected = selected === network ? null : network;
        }
    }

    Item {
        width: root.width
        height: 24

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: Net.enabled ? Icons.wifi : Icons.wifiOff
                size: 15
            }
            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "Wi-Fi: " + (Net.enabled ? "Enabled" : "Disabled")
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
        Switch {
            x: 162
            anchors.verticalCenter: parent.verticalCenter
            checked: Net.enabled
            onToggled: Net.toggle()
        }
        TextBox {
            id: search
            anchors.right: parent.right
            width: 160
            icon: Icons.search
            placeholder: "Search networks..."
        }
    }

    Label {
        visible: !Net.wifi
        text: "No Wi-Fi adapter found (is NetworkManager running?)"
        dim: true
        font.pixelSize: 11
    }

    Label {
        visible: Net.active !== null
        text: "Connected Network"
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }
    Column {
        visible: Net.active !== null
        width: root.width
        spacing: 2

        Item {
            width: root.width
            height: 24

            Icon {
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: Net.active ? Icons.wifiBars[Net.signalLevel(Net.active.signalStrength)] : Icons.wifi
            }
            Label {
                x: 32
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 180
                text: Net.active ? Net.active.name : ""
                font.pixelSize: 11
            }
            Button {
                id: leave
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "Disconnect"
                onClicked: Net.active.disconnect()
            }
            Icon {
                anchors.right: leave.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.signal
                size: 14
            }
        }
        Label {
            x: 32
            text: [
                Net.address ? "IP: " + Net.address : "",
                Net.rate ? "Speed: " + Net.rate : "",
                Net.active ? "Security: " + Net.securityName(Net.active) : ""
            ].filter(Boolean).join("    ")
            dim: true
            font.pixelSize: 10
        }
    }

    Label {
        visible: Net.enabled
        text: root.shown.length ? "Available Networks" : "Scanning..."
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }

    Repeater {
        // ScriptModel keeps rows (and a half-typed password) while signals change
        model: ScriptModel {
            values: Net.enabled ? root.shown : []
        }

        Column {
            id: entry

            required property var modelData
            width: root.width
            spacing: 3

            Connections {
                target: entry.modelData
                function onConnectionFailed(reason) {
                    root.failed = entry.modelData.name;
                    root.selected = entry.modelData;
                }
            }

            Item {
                width: root.width
                height: 25

                Icon {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: Icons.wifiBars[Net.signalLevel(entry.modelData.signalStrength)]
                }
                Column {
                    x: 32
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 160

                    Label {
                        width: parent.width
                        text: entry.modelData.name
                        font.pixelSize: 11
                    }
                    Label {
                        text: Net.securityName(entry.modelData)
                            + (entry.modelData.signalStrength > 0.6 ? ", Strong" : "")
                            + (entry.modelData.known ? ", Saved" : "")
                        dim: true
                        font.pixelSize: 9
                    }
                }
                Button {
                    id: join
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.stateChanging ? "Connecting…" : "Connect"
                    onClicked: root.connectTo(entry.modelData)
                }
                Icon {
                    visible: entry.modelData.security !== WifiSecurityType.Open
                    anchors.right: join.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: Icons.lock
                    size: 12
                }
            }

            Row {
                visible: root.selected === entry.modelData
                x: 32
                spacing: 8

                TextBox {
                    id: password
                    width: root.width - 140
                    secret: true
                    placeholder: root.failed === entry.modelData.name ? "Wrong password, try again" : "Password"
                    onAccepted: value => {
                        if (value.length >= 8) {
                            root.selected = null;
                            entry.modelData.connectWithPsk(value);
                        }
                    }
                    onVisibleChanged: if (visible) input.forceActiveFocus()
                }
                Button {
                    text: "Join"
                    highlighted: true
                    onClicked: password.accepted(password.text)
                }
            }
        }
    }
}

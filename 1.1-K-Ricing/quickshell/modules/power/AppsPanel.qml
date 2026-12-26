import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.components
import qs.services

// Running apps with their CPU/RAM use, from the SUPER menu. Totals are per
// app name (all its processes together); the cross ends every one of them.
PanelWindow {
    id: panel

    WlrLayershell.namespace: "kricing-apps"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "transparent"

    property var apps: []

    Component.onCompleted: refresh()

    function refresh() {
        if (!proc.running)
            proc.running = true;
    }
    function kill(pids: var) {
        for (const pid of pids)
            Quickshell.execDetached(["kill", String(pid)]);
        again.restart();
    }
    function parse(text: string) {
        // Our own shell and friends are never offered for killing.
        const skip = ["qs", "quickshell", "kitty", "Hyprland", "hyprlock", "systemd",
                      "(sd-pam)", "fish", "zsh", "bash", "sh", "ps", "dbus-daemon"];
        const byName = {};
        for (const line of text.split("\n")) {
            const p = line.trim().split(/\s+/);
            if (p.length < 5)
                continue;
            const name = p[1].split("/").pop();
            if (skip.includes(name))
                continue;
            const rss = parseInt(p[4]) || 0;
            if (rss === 0)
                continue;
            const app = byName[name] || (byName[name] = { name: name, cpu: 0, memMb: 0, pids: [] });
            app.cpu += parseFloat(p[2]) || 0;
            app.memMb += Math.round(rss / 1024);
            if (app.pids.length < 32)
                app.pids.push(parseInt(p[0]));
        }
        panel.apps = Object.values(byName)
            .sort((a, b) => (b.cpu + b.memMb / 50) - (a.cpu + a.memMb / 50))
            .slice(0, 10);
    }

    Process {
        id: proc
        command: ["ps", "-eo", "pid=,comm=,%cpu=,%mem=,rss="]
        stdout: StdioCollector {
            onStreamFinished: panel.parse(this.text)
        }
    }
    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: panel.refresh()
    }
    Timer {
        id: again
        interval: 700
        onTriggered: panel.refresh()
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.hsla(Theme.hue, Theme.tint, 0.05, 0.5)

        MouseArea {
            anchors.fill: parent
            onClicked: Panels.close()
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(560, panel.width - 32)
            implicitHeight: body.implicitHeight + 24
            radius: 12
            color: Theme.bgSolid
            border.width: 1
            border.color: Theme.borderStrong

            Column {
                id: body
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 12
                }
                spacing: 10
                focus: true

                Keys.onEscapePressed: Panels.current = "power"

                Row {
                    width: parent.width
                    spacing: 10

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Running apps"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    Item {
                        width: parent.width - refreshBtn.width - backBtn.width - 40
                        height: 1
                    }
                    IconButton {
                        id: refreshBtn
                        anchors.verticalCenter: parent.verticalCenter
                        icon: Icons.refresh
                        onClicked: panel.refresh()
                    }
                    Button {
                        id: backBtn
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Power menu"
                        onClicked: Panels.current = "power"
                    }
                }

                Label {
                    visible: panel.apps.length === 0
                    text: "Nothing much running right now."
                    dim: true
                    font.pixelSize: 11
                }

                Repeater {
                    model: panel.apps

                    Rectangle {
                        required property var modelData
                        width: parent.width
                        height: 44
                        radius: 8
                        color: Theme.surface

                        AppIcon {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            source: Quickshell.iconPath(parent.modelData.name.toLowerCase(), true)
                            name: parent.modelData.name
                            size: 24
                        }
                        Label {
                            x: 44
                            anchors.verticalCenter: parent.verticalCenter
                            width: 150
                            text: parent.modelData.name
                            elide: Text.ElideRight
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        Label {
                            x: 200
                            anchors.verticalCenter: parent.verticalCenter
                            mono: true
                            dim: true
                            text: "CPU " + Math.round(parent.modelData.cpu) + "%  ·  RAM "
                                + parent.modelData.memMb + " MB"
                            font.pixelSize: 11
                        }
                        IconButton {
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            icon: Icons.close
                            iconColor: Theme.danger
                            onClicked: panel.kill(parent.modelData.pids)
                        }
                    }
                }

                Label {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: "Totals per app, refreshed every 3 seconds. The cross ends the app."
                    dim: true
                    font.pixelSize: 10
                }
            }
        }
    }
}

import Quickshell
import Quickshell.Io
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Storage" + (SysInfo.disk ? " (" + SysInfo.disk + ")" : "")

    property var disks: []

    function human(bytes: real): string {
        return bytes >= 1e9 ? (bytes / 1073741824).toFixed(1) + " GiB" : (bytes / 1048576).toFixed(0) + " MiB";
    }

    Process {
        running: true
        command: ["df", "-B1", "--output=target,size,used,avail", "-x", "tmpfs", "-x", "devtmpfs", "-x", "efivarfs", "-x", "overlay"]
        stdout: StdioCollector {
            onStreamFinished: {
                page.disks = this.text.trim().split("\n").slice(1).map(line => {
                    const parts = line.trim().split(/\s+/);
                    return { mount: parts[0], size: Number(parts[1]), used: Number(parts[2]), free: Number(parts[3]) };
                }).filter(d => d.size > 1e9 && (d.mount === "/" || d.mount.startsWith("/home") || d.mount.startsWith("/run/media") || d.mount.startsWith("/mnt")))
                    .filter((d, i, all) => all.findIndex(o => o.size === d.size && o.used === d.used) === i);
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Drives"

        Repeater {
            model: page.disks

            Column {
                id: disk

                required property var modelData
                width: page.width - 28
                spacing: 4

                SettingRow {
                    width: parent.width
                    label: disk.modelData.mount === "/" ? "System (/)" : disk.modelData.mount
                    Label {
                        text: page.human(disk.modelData.used) + " used  •  " + page.human(disk.modelData.free) + " free"
                        font.pixelSize: 10
                    }
                }
                Rectangle {
                    width: parent.width
                    height: 8
                    radius: 4
                    color: Theme.surfaceActive

                    Rectangle {
                        width: parent.width * disk.modelData.used / Math.max(1, disk.modelData.size)
                        height: parent.height
                        radius: 4
                        color: disk.modelData.used / disk.modelData.size > 0.9 ? Theme.danger : Theme.accent
                    }
                }
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Free up space"

        Row {
            spacing: 8

            Button {
                icon: Icons.trash
                text: "Clean package cache"
                onClicked: Quickshell.execDetached([Config.options.terminal, "-e", "sh", "-c", "sudo paccache -rk1; sudo pacman -Sc; echo; read -rp 'Press Enter to close' _"])
            }
            Button {
                icon: Icons.harddisk
                text: "Browse files"
                onClicked: Quickshell.execDetached([Config.options.terminal, "-e", "yazi", Config.home])
            }
        }
    }
}

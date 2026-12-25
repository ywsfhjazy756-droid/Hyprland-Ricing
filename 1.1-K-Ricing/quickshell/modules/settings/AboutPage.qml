import Quickshell
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "About System"

    Label {
        mono: true
        text: SysInfo.user + "@" + SysInfo.hostname
        font.pixelSize: 15
        font.weight: Font.Bold
    }

    Section {
        width: page.width - 28

        Repeater {
            model: [
                { key: "OS", value: SysInfo.osName },
                { key: "Host", value: SysInfo.host },
                { key: "Kernel", value: SysInfo.kernel },
                { key: "Window manager", value: "Hyprland (Wayland)" },
                { key: "Shell", value: "Quickshell + K-Ricing 1.1" },
                { key: "CPU", value: SysInfo.cpuModel },
                { key: "GPU", value: SysInfo.gpu },
                { key: "Memory", value: SysInfo.gib(SysInfo.memTotal) },
                { key: "Uptime", value: SysInfo.uptime }
            ]

            SettingRow {
                id: line

                required property var modelData
                width: page.width - 28
                label: modelData.key

                Label {
                    width: Math.min(implicitWidth, 320)
                    text: line.modelData.value || "—"
                    font.pixelSize: 11
                }
            }
        }
    }

    Row {
        spacing: 8

        Button {
            icon: Icons.info
            text: "fastfetch"
            onClicked: Quickshell.execDetached([Config.options.terminal, "--hold", "-e", "fastfetch"])
        }
        Button {
            icon: Icons.refresh
            text: "Reload Hyprland"
            onClicked: Quickshell.execDetached(["hyprctl", "reload"])
        }
    }
}

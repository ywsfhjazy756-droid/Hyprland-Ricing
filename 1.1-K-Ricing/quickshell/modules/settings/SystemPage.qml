import Quickshell
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "System"

    component Meter: Rectangle {
        property real value: 0
        height: 6
        radius: 3
        color: Theme.surfaceActive

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, parent.value))
            height: parent.height
            radius: 3
            color: Theme.accent

            Behavior on width {
                NumberAnimation {
                    duration: 300
                }
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Processor"

        SettingRow {
            width: parent.width
            label: SysInfo.cpuModel || "CPU"
            Label {
                text: Math.round(SysInfo.cpu * 100) + "%"
                font.pixelSize: 11
            }
        }
        Meter {
            width: parent.width
            value: SysInfo.cpu
        }
        Repeater {
            model: SysInfo.cores.length

            Row {
                id: core

                required property int index
                spacing: 8

                Label {
                    width: 50
                    text: "Core " + (core.index + 1)
                    dim: true
                    font.pixelSize: 10
                }
                Meter {
                    anchors.verticalCenter: parent.verticalCenter
                    width: page.width - 28 - 100
                    value: SysInfo.cores[core.index] || 0
                }
                Label {
                    text: Math.round((SysInfo.cores[core.index] || 0) * 100) + "%"
                    dim: true
                    font.pixelSize: 10
                }
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Memory"

        SettingRow {
            width: parent.width
            label: "RAM"
            Label {
                text: SysInfo.gib(SysInfo.memUsed) + " / " + SysInfo.gib(SysInfo.memTotal)
                font.pixelSize: 11
            }
        }
        Meter {
            width: parent.width
            value: SysInfo.mem
        }
        SettingRow {
            width: parent.width
            visible: SysInfo.swapTotal > 0
            label: "Swap"
            Label {
                text: SysInfo.gib(SysInfo.swapUsed) + " / " + SysInfo.gib(SysInfo.swapTotal)
                font.pixelSize: 11
            }
        }
        Meter {
            width: parent.width
            visible: SysInfo.swapTotal > 0
            value: SysInfo.swapUsed / Math.max(1, SysInfo.swapTotal)
        }
    }

    Section {
        width: page.width - 28
        title: "Host & OS"

        Repeater {
            model: [
                { key: "Host", value: SysInfo.host },
                { key: "OS", value: SysInfo.osName },
                { key: "Kernel", value: SysInfo.kernel },
                { key: "Graphics", value: SysInfo.gpu },
                { key: "Uptime", value: SysInfo.uptime }
            ]

            SettingRow {
                id: fact

                required property var modelData
                width: page.width - 28
                label: modelData.key

                Label {
                    width: Math.min(implicitWidth, 320)
                    text: fact.modelData.value || "—"
                    font.pixelSize: 11
                }
            }
        }
    }

    Button {
        icon: Icons.speedometer
        text: "Open btop"
        onClicked: Quickshell.execDetached([Config.options.terminal, "-e", "btop"])
    }
}

import QtQuick
import qs.components
import qs.services

// The overview page from the mockup: network first, then quick sections.
Page {
    id: page
    title: "Wi-Fi & Network Settings"

    WifiSection {
        width: page.width - 28
    }
    Section {
        width: page.width - 28
        title: "Bluetooth & Devices"

        BluetoothSection {
            width: parent.width
        }
    }
    Section {
        width: page.width - 28
        title: "Brightness & Display"

        DisplaySection {
            width: parent.width
        }
    }
    Section {
        width: page.width - 28
        title: "Audio"

        AudioSection {
            width: parent.width
        }
    }
    Section {
        width: page.width - 28
        title: "System Information"

        Label {
            width: parent.width
            text: [
                SysInfo.host,
                SysInfo.cpuModel.replace(/ @.*$/, ""),
                "RAM: " + Math.round(SysInfo.memTotal / 1048576) + "GB",
                SysInfo.disk.replace(" ", ": ")
            ].filter(Boolean).join(" | ")
            font.pixelSize: 10
        }
    }
}

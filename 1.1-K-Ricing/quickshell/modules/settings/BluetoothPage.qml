import Quickshell
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Bluetooth"

    Section {
        width: page.width - 28

        BluetoothSection {
            width: parent.width
        }
    }
    Label {
        width: page.width - 28
        text: "Phones that ask for a PIN need the terminal tool:"
        dim: true
        wrapMode: Text.Wrap
        font.pixelSize: 10
    }
    Button {
        text: "Open bluetoothctl"
        onClicked: Quickshell.execDetached([Config.options.terminal, "-e", "bluetoothctl"])
    }
}

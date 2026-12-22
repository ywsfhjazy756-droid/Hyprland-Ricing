import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.components
import qs.services

// "System Settings" (SUPER+I): sidebar + one page at a time.
FloatingWindow {
    id: win

    title: "System Settings"
    implicitWidth: 676
    implicitHeight: 656
    minimumSize: Qt.size(560, 420)
    color: Theme.bgSolid

    // closed by the compositor (SUPER+Q) rather than by our own buttons
    onClosed: Panels.settingsOpen = false

    readonly property var pages: ({
        system: systemPage, network: networkPage, bluetooth: bluetoothPage, display: displayPage,
        audio: audioPage, power: powerPage, appearance: appearancePage, keyboard: keyboardPage,
        storage: storagePage, apps: appsPage, about: aboutPage
    })

    function hyprWindow(command: string) {
        Hyprland.dispatch("hl.dsp.window." + command);
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.settingsOpen = false

        // title bar
        Item {
            id: titlebar
            width: parent.width
            height: 30

            Label {
                anchors.centerIn: parent
                text: "System Settings"
                font.pixelSize: 11
            }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                IconButton {
                    icon: Icons.minimize
                    size: 11
                    // Hyprland has no minimise: close, SUPER+I brings it back
                    onClicked: Panels.settingsOpen = false
                }
                IconButton {
                    icon: Icons.maximize
                    size: 11
                    onClicked: win.hyprWindow("fullscreen({ mode = \"maximized\", window = \"title:^(System Settings)$\" })")
                }
                IconButton {
                    icon: Icons.close
                    size: 11
                    onClicked: Panels.settingsOpen = false
                }
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.border
            }
        }

        Sidebar {
            id: sidebar
            anchors.top: titlebar.bottom
            anchors.bottom: parent.bottom
            width: 186
        }
        Rectangle {
            id: divider
            anchors.left: sidebar.right
            anchors.top: titlebar.bottom
            anchors.bottom: parent.bottom
            width: 1
            color: Theme.border
        }
        Loader {
            anchors.left: divider.right
            anchors.right: parent.right
            anchors.top: titlebar.bottom
            anchors.bottom: parent.bottom
            sourceComponent: win.pages[Panels.settingsPage] || networkPage
        }
    }

    Component {
        id: systemPage
        SystemPage {}
    }
    Component {
        id: networkPage
        NetworkPage {}
    }
    Component {
        id: bluetoothPage
        BluetoothPage {}
    }
    Component {
        id: displayPage
        DisplayPage {}
    }
    Component {
        id: audioPage
        AudioPage {}
    }
    Component {
        id: powerPage
        PowerPage {}
    }
    Component {
        id: appearancePage
        AppearancePage {}
    }
    Component {
        id: keyboardPage
        KeyboardPage {}
    }
    Component {
        id: storagePage
        StoragePage {}
    }
    Component {
        id: appsPage
        AppsPage {}
    }
    Component {
        id: aboutPage
        AboutPage {}
    }
}

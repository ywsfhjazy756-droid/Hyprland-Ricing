pragma Singleton
import Quickshell
import Quickshell.Hyprland
import QtQuick

// Which overlay is open. Only one panel at a time.
Singleton {
    id: root

    property string current: "" // "", "control", "notifications", "wallpaper", "power", "apps"
    property bool settingsOpen: false
    property string settingsPage: "network"
    property var barWindows: []

    onCurrentChanged: {
        if (current === "notifications")
            Notifs.unread = 0;
    }

    function toggle(name: string) {
        current = current === name ? "" : name;
    }
    function close() {
        current = "";
    }
    function openSettings(page: string) {
        if (page)
            settingsPage = page;
        current = "";
        if (settingsOpen)
            Hyprland.dispatch("hl.dsp.focus({ window = \"title:^(System Settings)$\" })");
        settingsOpen = true;
    }
    function toggleSettings() {
        if (settingsOpen)
            settingsOpen = false;
        else
            openSettings("");
    }
}

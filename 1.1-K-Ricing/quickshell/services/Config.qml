pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// User settings (~/.config/kricing/settings.json) and the paths used everywhere.
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || home + "/.config"
    readonly property string configDir: configHome + "/kricing"
    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || home + "/.local/state") + "/kricing"
    readonly property string dataDir: (Quickshell.env("XDG_DATA_HOME") || home + "/.local/share") + "/kricing"
    readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    readonly property string scripts: configHome + "/hypr/scripts"
    readonly property string wallpaperDir: home + "/Pictures/Wallpapers"
    readonly property alias options: adapter

    function url(path: string): string {
        return path ? "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F") : "";
    }

    FileView {
        path: root.configDir + "/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property string wallpaper: ""
            property string themeMode: "auto"     // "auto" (from wallpaper) | "mono"
            property bool blur: true
            property bool animations: true
            property bool desktopClock: false
            property bool widgets: true
            property string lockClockStyle: "blocky" // blocky | minimal | mono
            property int gapsIn: 5
            property int gapsOut: 14
            property int rounding: 10
            property int borderSize: 2
            property real terminalOpacity: 0.88
            property bool nightLight: false
            property int nightTemperature: 4500
            property bool doNotDisturb: false
            property int lockAfter: 5             // minutes, 0 = never
            property int screenOffAfter: 6
            property int suspendAfter: 20
            property string terminal: "kitty"
            property string browser: "firefox"
            property string fileManager: "thunar"
            property var autostart: []
        }
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", configDir, stateDir])
}

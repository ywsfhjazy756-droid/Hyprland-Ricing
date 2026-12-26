pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Laptop backlight through brightnessctl.
Singleton {
    id: root

    property real value: 1
    property bool available: false

    function refresh() {
        query.running = true;
    }
    function set(v: real) {
        value = Math.max(0.02, Math.min(1, v));
        apply.restart();
    }

    Timer {
        id: apply
        interval: 40
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "-c", "backlight", "set", Math.round(root.value * 100) + "%"])
    }

    Process {
        id: query
        command: ["brightnessctl", "-m", "-c", "backlight", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const fields = this.text.trim().split(",");
                if (fields.length >= 4) {
                    root.value = parseInt(fields[3]) / 100;
                    root.available = true;
                }
            }
        }
    }

    Component.onCompleted: refresh()
}

import Quickshell.Io
import QtQuick
import qs.components
import qs.services

// Brightness, night light and resolution.
Column {
    id: root

    property string resolution: "—"
    spacing: 2
    Component.onCompleted: Brightness.refresh()

    SliderRow {
        width: root.width
        label: "Screen Brightness (" + Math.round(Brightness.value * 100) + "%)"
        icon: Icons.brightness
        value: Brightness.value
        onMoved: v => Brightness.set(v)
    }
    SliderRow {
        width: root.width
        label: Config.options.nightLight ? "Night Light (" + Config.options.nightTemperature + " K)" : "Night Light (Warmth)"
        icon: Config.options.nightLight ? Icons.sun : Icons.nightLight
        // left = neutral (6500 K), right = warm (2500 K)
        value: Config.options.nightLight ? (6500 - Config.options.nightTemperature) / 4000 : 0
        onIconClicked: Session.toggleNightLight()
        onMoved: v => {
            Config.options.nightTemperature = Math.round((6500 - v * 4000) / 100) * 100;
            Config.options.nightLight = v > 0.01;
        }
    }
    SettingRow {
        width: root.width
        label: "Display Resolution"

        Label {
            text: root.resolution
            font.pixelSize: 11
        }
    }

    Process {
        running: true
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.resolution = JSON.parse(this.text)
                        .map(m => m.width + "x" + m.height + " @ " + Math.round(m.refreshRate) + "Hz")
                        .join(", ");
                } catch (error) {
                    console.warn("hyprctl monitors:", error);
                }
            }
        }
    }
}

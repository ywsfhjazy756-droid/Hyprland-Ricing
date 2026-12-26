import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.services

// Centered, click-through volume / brightness / keyboard cards.
PanelWindow {
    id: panel

    WlrLayershell.namespace: "kricing-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    implicitWidth: 404
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"

    Column {
        id: column
        spacing: 14

        OsdCard {
            visible: Osd.volume
            icon: Audio.muted ? Icons.volumeMute : Audio.volume > 0.5 ? Icons.volumeHigh : Icons.volumeMedium
            label: Audio.muted ? "Volume: muted" : "Volume: " + Math.round(Audio.volume * 100) + "%"
            value: Audio.muted ? 0 : Audio.volume
        }
        OsdCard {
            visible: Osd.brightness
            icon: Icons.sun
            label: "Brightness: " + Math.round(Brightness.value * 100) + "%"
            value: Brightness.value
        }
        OsdCard {
            visible: Osd.layout
            icon: Icons.translate
            label: "Keyboard: " + (Session.arabic ? "العربية" : Session.layout)
        }
    }
}

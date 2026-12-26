pragma Singleton
import Quickshell
import QtQuick

// Monochrome by default; picks up a gentle tint from colourful wallpapers.
Singleton {
    id: root

    readonly property string uiFont: "Inter"
    readonly property string monoFont: "JetBrainsMono Nerd Font"

    property real hue: 0
    property real tint: 0 // saturation of the dark surfaces (0 = pure greys)

    readonly property color bg: Qt.hsla(hue, tint, 0.085, 0.96)
    readonly property color bgSolid: Qt.hsla(hue, tint, 0.075, 1)
    readonly property color surface: Qt.hsla(hue, tint, 0.15, 1)
    readonly property color surfaceHover: Qt.hsla(hue, tint, 0.21, 1)
    readonly property color surfaceActive: Qt.hsla(hue, tint, 0.28, 1)
    readonly property color text: Qt.hsla(hue, tint * 0.5, 0.93, 1)
    readonly property color textDim: Qt.hsla(hue, tint * 0.4, 0.62, 1)
    readonly property color textFaint: Qt.hsla(hue, tint * 0.3, 0.40, 1)
    readonly property color accent: Qt.hsla(hue, tint > 0 ? 0.35 : 0, tint > 0 ? 0.82 : 0.93, 1)
    readonly property color onAccent: Qt.hsla(hue, tint, 0.09, 1)
    readonly property color border: Qt.hsla(hue, tint, 0.85, 0.09)
    readonly property color borderStrong: Qt.hsla(hue, tint, 0.85, 0.28)
    readonly property color danger: "#e06c6c"

    // Frosted light card (lock screen, desktop clock): slate blue when monochrome.
    readonly property real inkHue: tint > 0 ? hue : 0.61
    readonly property color ink: Qt.hsla(inkHue, tint > 0 ? 0.36 : 0.20, tint > 0 ? 0.37 : 0.30, 1)
    readonly property color frost: Qt.hsla(inkHue, tint > 0 ? 0.26 : 0.12, 0.92, 0.87)

    ColorQuantizer {
        id: quantizer
        source: Config.url(Config.options.wallpaper)
        depth: 3
        rescaleSize: 48
        onColorsChanged: root.pick()
    }

    Connections {
        target: Config.options
        function onThemeModeChanged() {
            root.pick();
        }
    }

    function pick() {
        let x = 0, y = 0, weight = 0;
        const colors = quantizer.colors;
        for (const c of colors) {
            if (c.hslHue < 0)
                continue;
            const chroma = c.hslSaturation * (1 - Math.abs(2 * c.hslLightness - 1));
            x += chroma * Math.cos(2 * Math.PI * c.hslHue);
            y += chroma * Math.sin(2 * Math.PI * c.hslHue);
            weight += chroma;
        }
        const average = colors.length ? weight / colors.length : 0;
        if (Config.options.themeMode === "mono" || average < 0.045) {
            hue = 0;
            tint = 0;
            return;
        }
        hue = (Math.atan2(y, x) / (2 * Math.PI) + 1) % 1;
        tint = Math.min(0.28, 0.10 + average);
    }
}

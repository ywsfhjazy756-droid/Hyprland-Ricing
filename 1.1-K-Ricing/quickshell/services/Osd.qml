pragma Singleton
import Quickshell
import QtQuick

// On-screen volume / brightness / keyboard popups.
Singleton {
    id: root

    property bool volume: false
    property bool brightness: false
    property bool layout: false
    readonly property bool active: volume || brightness || layout
    property bool armed: false // ignore the changes reported while starting up

    function show(kind: string) {
        if (kind !== "layout" && Panels.current === "control")
            return;
        if (kind === "volume") {
            volume = true;
            volumeTimer.restart();
        } else if (kind === "brightness") {
            brightness = true;
            brightnessTimer.restart();
        } else if (kind === "layout") {
            layout = true;
            layoutTimer.restart();
        }
    }

    Timer {
        interval: 2000
        running: true
        onTriggered: root.armed = true
    }
    Timer {
        id: volumeTimer
        interval: 1600
        onTriggered: root.volume = false
    }
    Timer {
        id: brightnessTimer
        interval: 1600
        onTriggered: root.brightness = false
    }
    Timer {
        id: layoutTimer
        interval: 1100
        onTriggered: root.layout = false
    }

    Connections {
        target: Audio
        function onVolumeChanged() {
            if (root.armed && !Audio.quiet())
                root.show("volume");
        }
        function onMutedChanged() {
            if (root.armed && !Audio.quiet())
                root.show("volume");
        }
    }
}

import QtQuick
import qs.components
import qs.services

// Master volume, microphone and devices.
Column {
    id: root

    property bool inputs: false // also list input devices
    spacing: 2

    SliderRow {
        width: root.width
        label: "Master Volume (" + Math.round(Audio.volume * 100) + "%)"
        icon: Audio.muted ? Icons.volumeMute : Icons.volumeHigh
        value: Audio.volume
        onIconClicked: Audio.toggleMute()
        onMoved: v => Audio.setVolume(v)
    }
    SliderRow {
        width: root.width
        label: "Microphone Input (" + Math.round(Audio.micVolume * 100) + "%)"
        icon: Audio.micMuted ? Icons.micOff : Icons.mic
        value: Audio.micVolume
        onIconClicked: Audio.toggleMic()
        onMoved: v => Audio.setMicVolume(v)
    }
    Choice {
        width: root.width
        label: "Output"
        options: Audio.outputs.map(n => ({ text: Audio.label(n), value: n }))
        current: Audio.sink
        onChosen: node => Audio.useSink(node)
    }
    Choice {
        visible: root.inputs
        width: root.width
        label: "Input"
        options: Audio.inputs.map(n => ({ text: Audio.label(n), value: n }))
        current: Audio.source
        onChosen: node => Audio.useSource(node)
    }
}

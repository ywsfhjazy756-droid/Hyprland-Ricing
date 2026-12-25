import Quickshell
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Audio & Volume"

    Section {
        width: page.width - 28
        title: "Devices"

        AudioSection {
            width: parent.width
            inputs: true
        }
    }
    Section {
        width: page.width - 28
        title: "Applications"

        Label {
            visible: Audio.streams.length === 0
            text: "Nothing is playing"
            dim: true
            font.pixelSize: 11
        }
        Repeater {
            model: ScriptModel {
                values: Audio.streams
            }

            SliderRow {
                id: app

                required property var modelData
                width: page.width - 28
                label: modelData.properties["application.name"] || Audio.label(modelData)
                hint: modelData.properties["media.name"] || ""
                icon: modelData.audio.muted ? Icons.volumeMute : Icons.volumeHigh
                value: modelData.audio.volume
                onIconClicked: app.modelData.audio.muted = !app.modelData.audio.muted
                onMoved: v => app.modelData.audio.volume = v
            }
        }
    }
}

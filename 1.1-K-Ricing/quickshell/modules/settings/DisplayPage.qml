import QtQuick
import qs.services

Page {
    id: page
    title: "Display & Brightness"

    Section {
        width: page.width - 28

        DisplaySection {
            width: parent.width
        }
    }
    Section {
        width: page.width - 28
        title: "Idle screen"

        StepRow {
            width: parent.width
            label: "Turn the screen off after"
            value: Config.options.screenOffAfter
            to: 60
            suffix: " min"
            zeroText: "Never"
            onChanged: v => Config.options.screenOffAfter = v
        }
    }
}

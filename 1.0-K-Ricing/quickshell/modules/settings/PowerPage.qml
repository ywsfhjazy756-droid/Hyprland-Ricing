import Quickshell.Services.UPower
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Power & Battery"

    readonly property var battery: UPower.displayDevice
    readonly property bool present: battery && battery.isPresent

    function duration(seconds: real): string {
        const h = Math.floor(seconds / 3600);
        const m = Math.floor(seconds / 60) % 60;
        return h + "h " + m + "m";
    }

    Section {
        width: page.width - 28
        title: "Battery"

        SettingRow {
            width: parent.width
            label: "Charge"
            Label {
                text: page.present ? Math.round(page.battery.percentage * 100) + "%" : "No battery"
                font.pixelSize: 11
            }
        }
        Rectangle {
            visible: page.present
            width: parent.width
            height: 8
            radius: 4
            color: Theme.surfaceActive

            Rectangle {
                width: parent.width * (page.present ? page.battery.percentage : 0)
                height: parent.height
                radius: 4
                color: Theme.accent
            }
        }
        SettingRow {
            width: parent.width
            visible: page.present
            label: "State"
            Label {
                text: {
                    if (!page.present)
                        return "";
                    const b = page.battery;
                    if (b.state === UPowerDeviceState.Charging)
                        return "Charging" + (b.timeToFull > 0 ? ", full in " + page.duration(b.timeToFull) : "");
                    if (b.state === UPowerDeviceState.FullyCharged)
                        return "Fully charged";
                    return "On battery" + (b.timeToEmpty > 0 ? ", " + page.duration(b.timeToEmpty) + " left" : "");
                }
                font.pixelSize: 11
            }
        }
        SettingRow {
            width: parent.width
            visible: page.present && page.battery.healthSupported
            label: "Battery health"
            Label {
                text: page.present ? Math.round(page.battery.healthPercentage) + "%" : ""
                font.pixelSize: 11
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Power profile"

        Row {
            spacing: 8

            Repeater {
                model: [
                    { name: "Power saver", value: PowerProfile.PowerSaver },
                    { name: "Balanced", value: PowerProfile.Balanced },
                    { name: "Performance", value: PowerProfile.Performance }
                ]

                Button {
                    required property var modelData
                    visible: modelData.value !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                    text: modelData.name
                    highlighted: PowerProfiles.profile === modelData.value
                    onClicked: PowerProfiles.profile = modelData.value
                }
            }
        }
        Label {
            text: "Needs power-profiles-daemon (install.sh enables it)."
            dim: true
            font.pixelSize: 9
        }
    }

    Section {
        width: page.width - 28
        title: "When idle"

        StepRow {
            width: parent.width
            label: "Lock the screen after"
            hint: "Dims one minute before"
            value: Config.options.lockAfter
            to: 60
            suffix: " min"
            zeroText: "Never"
            onChanged: v => Config.options.lockAfter = v
        }
        StepRow {
            width: parent.width
            label: "Turn the screen off after"
            value: Config.options.screenOffAfter
            to: 60
            suffix: " min"
            zeroText: "Never"
            onChanged: v => Config.options.screenOffAfter = v
        }
        StepRow {
            width: parent.width
            label: "Suspend after"
            value: Config.options.suspendAfter
            to: 120
            step: 5
            suffix: " min"
            zeroText: "Never"
            onChanged: v => Config.options.suspendAfter = v
        }
    }

    Row {
        spacing: 8

        Button {
            icon: Icons.lock
            text: "Lock"
            onClicked: Session.lock()
        }
        Button {
            icon: Icons.moon
            text: "Sleep"
            onClicked: Session.suspend()
        }
        Button {
            icon: Icons.logout
            text: "Log out"
            onClicked: Session.logout()
        }
    }
}

import Quickshell
import Quickshell.Widgets
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Hyprland & Appearance"

    Section {
        width: page.width - 28
        title: "Wallpaper & colours"

        Row {
            spacing: 12

            ClippingRectangle {
                width: 160
                height: 90
                radius: 8
                color: Theme.surface

                Image {
                    anchors.fill: parent
                    source: Config.url(Config.options.wallpaper)
                    sourceSize.width: 320
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Column {
                spacing: 8

                Label {
                    text: Wallpapers.name(Config.options.wallpaper)
                    font.pixelSize: 11
                }
                Button {
                    icon: Icons.image
                    text: "Choose wallpaper (SUPER+W)"
                    onClicked: Panels.current = "wallpaper"
                }
                Row {
                    spacing: 6

                    Button {
                        text: "Colours from wallpaper"
                        highlighted: Config.options.themeMode === "auto"
                        onClicked: Config.options.themeMode = "auto"
                    }
                    Button {
                        text: "Monochrome"
                        highlighted: Config.options.themeMode === "mono"
                        onClicked: Config.options.themeMode = "mono"
                    }
                }
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Effects"

        SwitchRow {
            width: parent.width
            label: "Blur behind windows and panels"
            checked: Config.options.blur
            onToggled: Config.options.blur = !Config.options.blur
        }
        SwitchRow {
            width: parent.width
            label: "Animations"
            checked: Config.options.animations
            onToggled: Config.options.animations = !Config.options.animations
        }
        SwitchRow {
            width: parent.width
            label: "Game mode (SUPER+G)"
            hint: "No blur, gaps or animations + performance profile"
            checked: Session.gameMode
            onToggled: Session.toggleGameMode()
        }
        SwitchRow {
            width: parent.width
            label: "Desktop terminal widgets"
            hint: "Fastfetch, clock, matrix and momoi on workspace 1"
            checked: Config.options.widgets
            onToggled: {
                Config.options.widgets = !Config.options.widgets;
                // --force because settings.json is written after this runs
                const args = Config.options.widgets
                    ? [Config.scripts + "/widgets.py", "start", "--force"]
                    : [Config.scripts + "/widgets.py", "stop"];
                Quickshell.execDetached(args);
            }
        }
        SwitchRow {
            width: parent.width
            label: "Desktop clock"
            checked: Config.options.desktopClock
            onToggled: Config.options.desktopClock = !Config.options.desktopClock
        }
    }

    Section {
        width: page.width - 28
        title: "Lock screen"

        Choice {
            width: parent.width
            label: "Clock style"
            options: [
                { text: "Blocky digits", value: "blocky" },
                { text: "Minimal (Inter Light)", value: "minimal" },
                { text: "Mono", value: "mono" }
            ]
            current: Config.options.lockClockStyle
            onChosen: value => Config.options.lockClockStyle = value
        }
    }

    Section {
        width: page.width - 28
        title: "Windows"

        StepRow {
            width: parent.width
            label: "Corner rounding"
            value: Config.options.rounding
            to: 20
            suffix: " px"
            onChanged: v => Config.options.rounding = v
        }
        StepRow {
            width: parent.width
            label: "Gap between windows"
            value: Config.options.gapsIn
            to: 20
            suffix: " px"
            onChanged: v => Config.options.gapsIn = v
        }
        StepRow {
            width: parent.width
            label: "Gap around the screen"
            value: Config.options.gapsOut
            to: 40
            step: 2
            suffix: " px"
            onChanged: v => Config.options.gapsOut = v
        }
        StepRow {
            width: parent.width
            label: "Border thickness"
            value: Config.options.borderSize
            to: 5
            suffix: " px"
            onChanged: v => Config.options.borderSize = v
        }
        SliderRow {
            width: parent.width
            label: "Terminal opacity (" + Math.round(Config.options.terminalOpacity * 100) + "%)"
            icon: Icons.eye
            value: (Config.options.terminalOpacity - 0.4) / 0.6
            onMoved: v => Config.options.terminalOpacity = Math.round((0.4 + v * 0.6) * 100) / 100
        }
    }
}

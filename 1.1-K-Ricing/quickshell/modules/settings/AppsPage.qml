import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Apps & Startup"

    function addStartup(command: string) {
        const value = command.trim();
        if (value && !Config.options.autostart.includes(value))
            Config.options.autostart = Config.options.autostart.concat([value]);
    }
    function removeStartup(command: string) {
        Config.options.autostart = Config.options.autostart.filter(c => c !== command);
    }

    Section {
        width: page.width - 28
        title: "Default apps"

        Repeater {
            model: [
                { label: "Terminal", key: "terminal", hint: "SUPER + Return" },
                { label: "Web browser", key: "browser", hint: "SUPER + B" },
                { label: "File manager", key: "fileManager", hint: "SUPER + SHIFT + E" }
            ]

            SettingRow {
                id: app

                required property var modelData
                width: page.width - 28
                label: modelData.label
                hint: modelData.hint + "  •  press Enter to save"

                TextBox {
                    width: 180
                    text: Config.options[app.modelData.key]
                    onAccepted: value => {
                        if (value.trim())
                            Config.options[app.modelData.key] = value.trim();
                    }
                }
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Start with the session"

        Label {
            visible: Config.options.autostart.length === 0
            text: "Nothing extra yet."
            dim: true
            font.pixelSize: 11
        }
        Repeater {
            model: Config.options.autostart

            SettingRow {
                id: startup

                required property string modelData
                width: page.width - 28
                label: modelData

                IconButton {
                    icon: Icons.trash
                    size: 11
                    onClicked: page.removeStartup(startup.modelData)
                }
            }
        }
        Row {
            spacing: 8

            TextBox {
                id: command
                width: page.width - 28 - 80
                placeholder: "Command, e.g.  discord --start-minimized"
                onAccepted: value => {
                    page.addStartup(value);
                    text = "";
                }
            }
            Button {
                icon: Icons.plus
                text: "Add"
                onClicked: command.accepted(command.text)
            }
        }
    }
}

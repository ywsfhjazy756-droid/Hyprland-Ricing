import Quickshell.Io
import QtQuick
import qs.components
import qs.services

Page {
    id: page
    title: "Keyboard & Shortcuts"

    property var binds: []

    function keyName(key: string): string {
        const names = {
            left: "←", right: "→", up: "↑", down: "↓", return: "Enter", space: "Space", slash: "/",
            print: "PrtSc", mouse_down: "Scroll ↓", mouse_up: "Scroll ↑", "mouse:272": "Left drag",
            "mouse:273": "Right drag", xf86audioraisevolume: "Vol +", xf86audiolowervolume: "Vol −",
            xf86audiomute: "Mute", xf86audiomicmute: "Mic mute", xf86monbrightnessup: "Bright +",
            xf86monbrightnessdown: "Bright −", xf86audionext: "Next", xf86audioprev: "Previous",
            xf86audioplay: "Play", xf86audiopause: "Pause"
        };
        return names[key.toLowerCase()] || (key.length === 1 ? key.toUpperCase() : key);
    }

    function combo(bind: var): string {
        if (/^super_[lr]$/i.test(bind.key))
            return "Super (tap)";
        const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]]
            .filter(m => bind.modmask & m[0]).map(m => m[1]);
        return mods.concat([keyName(bind.key)]).join(" + ");
    }

    // One line per action: "Workspace 1..10" and the four arrow directions
    // are folded together, and alternative keys are listed side by side.
    readonly property var shortcuts: {
        const rows = [];
        const byText = {};
        for (const b of binds) {
            if (!b.description)
                continue;
            let text = b.description;
            let keys = combo(b);
            const workspace = text.match(/^(Workspace|Move window to workspace) (\d+)$/);
            const direction = text.match(/^(Focus|Move window) (left|right|up|down)$/);
            if (workspace) {
                if (workspace[2] !== "1")
                    continue;
                text = workspace[1] === "Workspace" ? "Switch to workspace" : workspace[1];
                keys = keys.replace(/1$/, "1…0");
            } else if (direction) {
                if (direction[2] !== "left")
                    continue;
                text = direction[1] === "Focus" ? "Focus window" : "Move window";
                keys = keys.replace(/←$/, "← → ↑ ↓");
            }
            if (byText[text]) {
                if (!byText[text].keys.includes(keys))
                    byText[text].keys += "  or  " + keys;
                continue;
            }
            byText[text] = { keys: keys, text: text };
            rows.push(byText[text]);
        }
        return rows;
    }

    Process {
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    page.binds = JSON.parse(this.text);
                } catch (error) {
                    console.warn("hyprctl binds:", error);
                }
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Layouts"

        SettingRow {
            width: parent.width
            label: "Current: " + (Session.layout || "English (US)")
            hint: "English + Arabic, switch with Alt + Shift"

            Button {
                icon: Icons.translate
                text: "Switch"
                onClicked: Session.nextLayout()
            }
        }
    }

    Section {
        width: page.width - 28
        title: "Shortcuts"

        Repeater {
            model: page.shortcuts

            SettingRow {
                id: shortcut

                required property var modelData
                width: page.width - 28
                label: modelData.text

                Rectangle {
                    width: keys.implicitWidth + 12
                    height: 18
                    radius: 4
                    color: Theme.surface

                    Label {
                        id: keys
                        anchors.centerIn: parent
                        mono: true
                        text: shortcut.modelData.keys
                        font.pixelSize: 10
                    }
                }
            }
        }
    }
}

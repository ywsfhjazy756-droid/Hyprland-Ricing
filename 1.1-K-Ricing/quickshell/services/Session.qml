pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

// Power actions, night light, game mode and the keyboard layout.
Singleton {
    id: root

    property bool gameMode: false
    property string layout: ""
    readonly property bool arabic: /arabic/i.test(layout)

    function lock() {
        Quickshell.execDetached(["sh", "-c", "pidof hyprlock || hyprlock"]);
    }
    function suspend() {
        lock();
        Quickshell.execDetached(["sh", "-c", "sleep 0.5; systemctl suspend"]);
    }
    function hibernate() {
        // Needs swap on disk (zram is not enough): say so instead of failing quietly
        Quickshell.execDetached(["sh", "-c",
            "if busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager CanHibernate"
            + " | grep -Eq 'yes|challenge'; then"
            + " { pidof hyprlock || hyprlock; } & sleep 1; systemctl hibernate;"
            + " else notify-send -a K-Ricing 'Hibernate is not set up' 'It needs a swap partition or file. See the README.'; fi"]);
    }
    function reboot() {
        Quickshell.execDetached(["systemctl", "reboot"]);
    }
    function poweroff() {
        Quickshell.execDetached(["systemctl", "poweroff"]);
    }
    function logout() {
        Hyprland.dispatch("hl.dsp.exit()");
    }
    function toggleGameMode() {
        Quickshell.execDetached([Config.scripts + "/gamemode.sh"]);
        recheck.restart();
    }
    function nextLayout() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "current", "next"]);
    }

    // Settings > Power writes a hypridle config and restarts the daemon.
    function idleConfig(): string {
        const o = Config.options;
        const dpms = state => "hyprctl dispatch 'hl.dsp.dpms({ action = \"" + state + "\" })'";
        const listener = (minutes, on, resume) => minutes > 0
            ? "\nlistener {\n    timeout = " + minutes * 60 + "\n    on-timeout = " + on + "\n"
                + (resume ? "    on-resume = " + resume + "\n" : "") + "}\n"
            : "";
        return "general {\n    lock_cmd = pidof hyprlock || hyprlock\n"
            + "    before_sleep_cmd = loginctl lock-session\n"
            + "    after_sleep_cmd = " + dpms("enable") + "\n}\n"
            + listener(o.lockAfter > 1 ? o.lockAfter - 1 : 0, "brightnessctl -s set 10%", "brightnessctl -r")
            + listener(o.lockAfter, "loginctl lock-session", "")
            + listener(o.screenOffAfter, dpms("disable"), dpms("enable"))
            + listener(o.suspendAfter, "systemctl suspend", "");
    }

    function applyNightLight() {
        const args = Config.options.nightLight
            ? ["temperature", String(Config.options.nightTemperature)]
            : ["identity"];
        Quickshell.execDetached(["hyprctl", "hyprsunset"].concat(args));
    }
    function toggleNightLight() {
        Config.options.nightLight = !Config.options.nightLight;
    }

    Timer {
        id: idleWriter
        interval: 800
        onTriggered: {
            idleFile.setText(root.idleConfig());
            restartIdle.restart();
        }
    }
    Timer {
        id: restartIdle
        interval: 400
        onTriggered: Quickshell.execDetached([Config.scripts + "/idle.sh"])
    }
    FileView {
        id: idleFile
        path: Config.stateDir + "/hypridle.conf"
        preload: false
        atomicWrites: true
    }

    Connections {
        target: Config.options
        function onLockAfterChanged() {
            idleWriter.restart();
        }
        function onScreenOffAfterChanged() {
            idleWriter.restart();
        }
        function onSuspendAfterChanged() {
            idleWriter.restart();
        }
        function onNightLightChanged() {
            root.applyNightLight();
        }
        function onNightTemperatureChanged() {
            warmth.restart();
        }
    }
    Timer {
        id: warmth
        interval: 80
        onTriggered: root.applyNightLight()
    }
    Timer {
        // hyprsunset needs a moment after login
        interval: 2500
        running: Config.options.nightLight
        onTriggered: root.applyNightLight()
    }

    FileView {
        id: gameFlag
        path: Config.runtimeDir + "/kricing-gamemode"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.gameMode = true
        onLoadFailed: root.gameMode = false
    }
    Timer {
        id: recheck
        interval: 600
        onTriggered: gameFlag.reload()
    }

    // Keyboard layout: ask once, then follow Hyprland's events.
    Process {
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const keyboards = JSON.parse(this.text).keyboards || [];
                    const main = keyboards.find(k => k.main) || keyboards[0];
                    if (main && !root.layout)
                        root.layout = main.active_keymap;
                } catch (error) {
                    console.warn("hyprctl devices:", error);
                }
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "activelayout")
                return;
            const name = event.data.slice(event.data.indexOf(",") + 1);
            if (!name || name === root.layout)
                return;
            const changed = root.layout !== "";
            root.layout = name;
            if (changed)
                Osd.show("layout");
        }
    }
}

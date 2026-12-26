//@ pragma IconTheme Papirus-Dark
//@ pragma Env QS_NO_RELOAD_POPUP=1

// K-Ricing 1.1 shell: bar, panels, notifications, OSD, wallpaper, settings.
// Run with:  qs -c kricing
import Quickshell
import Quickshell.Io
import QtQuick
import qs.modules.bar
import qs.modules.controlcenter
import qs.modules.notifications
import qs.modules.osd
import qs.modules.power
import qs.modules.settings
import qs.modules.wallpaper
import qs.services

ShellRoot {
    // Singletons that must run from the start
    readonly property var keep: [Notifs.history, Exporter.signature, Theme.bg, Wallpapers.current, Session.gameMode]

    Variants {
        model: Quickshell.screens
        Wallpaper {}
    }
    Variants {
        model: Config.options.desktopClock ? Quickshell.screens : []
        DesktopClock {}
    }
    Variants {
        model: Quickshell.screens
        Bar {}
    }

    LazyLoader {
        active: Panels.current === "control"
        component: ControlCenter {}
    }
    LazyLoader {
        active: Panels.current === "notifications"
        component: NotificationCenter {}
    }
    LazyLoader {
        active: Panels.current === "wallpaper"
        component: WallpaperPicker {}
    }
    LazyLoader {
        active: Panels.current === "power"
        component: PowerMenu {}
    }
    LazyLoader {
        active: Panels.current === "apps"
        component: AppsPanel {}
    }
    LazyLoader {
        active: Panels.settingsOpen
        component: SettingsWindow {}
    }
    LazyLoader {
        active: Notifs.popups.count > 0
        component: NotificationPopups {}
    }
    LazyLoader {
        active: Osd.active
        component: OsdWindow {}
    }

    // Keybinds talk to the shell through these (see hypr/modules/binds.lua)
    IpcHandler {
        target: "panels"

        function toggle(name: string): void {
            Panels.toggle(name);
        }
        function close(): void {
            Panels.close();
        }
    }
    IpcHandler {
        target: "settings"

        function open(page: string): void {
            Panels.openSettings(page);
        }
        function toggle(): void {
            Panels.toggleSettings();
        }
    }
    IpcHandler {
        target: "osd"

        function brightness(): void {
            Brightness.refresh();
            Osd.show("brightness");
        }
        function volume(): void {
            Osd.show("volume");
        }
    }
    IpcHandler {
        target: "wallpaper"

        function set(path: string): void {
            Wallpapers.set(path);
        }
        function next(): void {
            Wallpapers.next(1);
        }
    }
}

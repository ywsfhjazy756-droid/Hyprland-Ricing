pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Pictures found in ~/Pictures/Wallpapers.
Singleton {
    id: root

    property var files: []
    readonly property string current: Config.options.wallpaper

    function refresh() {
        list.running = true;
    }
    function set(path: string) {
        Config.options.wallpaper = path;
    }
    function next(step: int) {
        if (!files.length)
            return;
        const at = files.indexOf(current);
        set(files[(at + step + files.length) % files.length]);
    }
    function name(path: string): string {
        return path.split("/").pop().replace(/\.\w+$/, "").replace(/^kricing-/, "").replace(/[_-]+/g, " ");
    }

    Process {
        id: list
        running: true
        command: ["sh", "-c", "find -L \"$1\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' \\) | sort", "sh", Config.wallpaperDir]
        stdout: StdioCollector {
            onStreamFinished: {
                root.files = this.text.split("\n").filter(Boolean);
                if (!Config.options.wallpaper && root.files.length)
                    root.set(root.files.find(f => f.includes("kricing-crown")) || root.files[0]);
            }
        }
    }
}

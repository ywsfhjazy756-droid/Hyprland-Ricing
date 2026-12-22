pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// CPU and memory usage from /proc, plus static hardware facts.
Singleton {
    id: root

    property real cpu: 0
    property var cores: []
    property real memTotal: 0 // KiB
    property real memUsed: 0
    property real swapTotal: 0
    property real swapUsed: 0
    readonly property real mem: memTotal > 0 ? memUsed / memTotal : 0
    property string uptime: ""

    property string osName: ""
    property string kernel: ""
    property string host: ""
    property string cpuModel: ""
    property string gpu: ""
    property string hostname: ""
    property string disk: "" // e.g. "SSD 128GB"
    readonly property string user: Quickshell.env("USER") || ""

    property var previous: ({})

    function gib(kib: real): string {
        return (kib / 1048576).toFixed(2) + " GiB";
    }

    function readStat(content: string) {
        const usage = [];
        for (const line of content.split("\n")) {
            if (!line.startsWith("cpu"))
                continue;
            const parts = line.trim().split(/\s+/);
            const times = parts.slice(1, 9).map(Number);
            const idle = times[3] + times[4];
            const total = times.reduce((a, b) => a + b, 0);
            const last = previous[parts[0]] || { idle: 0, total: 0 };
            const span = total - last.total;
            const busy = span > 0 ? 1 - (idle - last.idle) / span : 0;
            previous[parts[0]] = { idle: idle, total: total };
            if (parts[0] === "cpu")
                cpu = busy;
            else
                usage.push(busy);
        }
        cores = usage;
    }

    function readMem(content: string) {
        const values = {};
        for (const line of content.split("\n")) {
            const match = line.match(/^(\w+):\s+(\d+)/);
            if (match)
                values[match[1]] = Number(match[2]);
        }
        memTotal = values.MemTotal || 0;
        memUsed = memTotal - (values.MemAvailable || 0);
        swapTotal = values.SwapTotal || 0;
        swapUsed = swapTotal - (values.SwapFree || 0);
    }

    function readUptime(content: string) {
        const seconds = Math.floor(Number(content.split(" ")[0]));
        const days = Math.floor(seconds / 86400);
        const hours = Math.floor(seconds / 3600) % 24;
        const minutes = Math.floor(seconds / 60) % 60;
        uptime = (days ? days + "d " : "") + (hours ? hours + "h " : "") + minutes + "m";
    }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: root.readStat(text())
    }
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: root.readMem(text())
    }
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        onLoaded: root.readUptime(text())
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            uptimeFile.reload();
        }
    }

    Process {
        running: true
        command: ["sh", "-c", [
                ". /etc/os-release 2>/dev/null; echo \"os=$PRETTY_NAME\"",
                "echo \"kernel=$(uname -r)\"",
                "echo \"host=$(cat /sys/devices/virtual/dmi/id/sys_vendor 2>/dev/null) $(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null)\"",
                "echo \"cpu=$(sed -n 's/^model name[^:]*: //p' /proc/cpuinfo | head -n1)\"",
                "echo \"gpu=$(lspci 2>/dev/null | sed -n 's/.*VGA compatible controller: //p' | head -n1)\"",
                "echo \"hostname=$(cat /etc/hostname 2>/dev/null || uname -n)\"",
                "echo \"disk=$(lsblk -bdno NAME,SIZE,ROTA,TYPE 2>/dev/null | awk '$4==\"disk\" && $1 !~ /^(zram|loop|ram)/ {print $2, $3; exit}')\""
            ].join("\n")]
        stdout: StdioCollector {
            onStreamFinished: {
                const info = {};
                for (const line of this.text.split("\n")) {
                    const at = line.indexOf("=");
                    if (at > 0)
                        info[line.slice(0, at)] = line.slice(at + 1).trim();
                }
                root.osName = info.os || "Linux";
                root.kernel = info.kernel || "";
                // "TOSHIBA Satellite C50-A" -> "Toshiba Satellite C50-A"
                root.host = (info.host || "").replace(/^[A-Z]{3,}\b/, v => v[0] + v.slice(1).toLowerCase());
                root.cpuModel = (info.cpu || "").replace(/\((R|TM)\)/gi, "").replace(/\s+CPU\b/, "").replace(/\s+/g, " ").trim();
                root.gpu = (info.gpu || "").replace(/\s*\(rev \w+\)$/, "").replace(" Corporation", "")
                    .replace(/ Graphics Controller$/, " Graphics");
                root.hostname = info.hostname || "";
                const [bytes, rotational] = (info.disk || "").split(" ").map(Number);
                root.disk = bytes ? (rotational ? "HDD " : "SSD ") + Math.round(bytes / 1e9) + "GB" : "";
            }
        }
    }
}

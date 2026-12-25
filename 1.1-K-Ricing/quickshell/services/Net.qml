pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

// Wi-Fi / Ethernet state (NetworkManager through Quickshell).
Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) || null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) || null
    readonly property bool enabled: Networking.wifiEnabled
    readonly property var networks: wifi ? wifi.networks.values : []
    readonly property var active: networks.find(n => n.connected) || null
    readonly property var available: networks.filter(n => !n.connected && n.name)
        .sort((a, b) => (b.known - a.known) || (b.signalStrength - a.signalStrength))
    readonly property string status: {
        if (wired && !active)
            return "Wired connection";
        if (!enabled)
            return "Off";
        return active ? "Connected: " + active.name : "Not connected";
    }
    readonly property string icon: {
        if (active)
            return Icons.wifiBars[signalLevel(active.signalStrength)];
        if (wired)
            return Icons.ethernet;
        return enabled ? Icons.wifi : Icons.wifiOff;
    }

    property string address: ""
    property string rate: ""

    function toggle() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }
    function scan(on: bool) {
        if (wifi)
            wifi.scannerEnabled = on;
    }
    function signalLevel(strength: real): int {
        return Math.max(1, Math.min(4, Math.ceil(strength * 4)));
    }
    function securityName(network: var): string {
        if (network.security === WifiSecurityType.Open)
            return "Open";
        return WifiSecurityType.toString(network.security).replace("Psk", "").replace("Sae", "WPA3")
            .replace("Wpa2", "WPA2").replace("Wpa3SuiteB192", "WPA3").replace("Wpa", "WPA");
    }
    function refreshDetails() {
        if (wifi)
            details.running = true;
    }

    onActiveChanged: refreshDetails()

    Process {
        id: details
        command: ["sh", "-c",
            "nmcli -g IP4.ADDRESS device show \"$1\" 2>/dev/null | head -n1; " +
            "nmcli -t -f IN-USE,RATE device wifi list ifname \"$1\" --rescan no 2>/dev/null | sed -n 's/^\\*://p'",
            "sh", root.wifi ? root.wifi.name : ""]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n");
                root.address = (lines[0] || "").replace(/\/\d+$/, "");
                root.rate = (lines[1] || "").replace("Mbit/s", "Mbps");
            }
        }
    }
}

pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick

// The notification server: popups + history (replaces dunst/mako).
Singleton {
    id: root

    property alias history: historyModel
    property alias popups: popupModel
    property int unread: 0
    property real now: Date.now()
    property var objects: ({})

    ListModel {
        id: historyModel
        dynamicRoles: true
    }
    ListModel {
        id: popupModel
        dynamicRoles: true
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = Date.now()
    }

    NotificationServer {
        keepOnReload: false
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: notification => {
            notification.tracked = true;
            root.receive(notification);
        }
    }

    // Apps with a white icon of our own, to keep the monochrome look.
    readonly property var monoIcons: ({ discord: "discord", vesktop: "discord", firefox: "firefox",
        spotify: "spotify", steam: "steam", "k-ricing": "settings" })

    function iconFor(n: var): string {
        if (n.image)
            return n.image;
        const mono = monoIcons[(n.appName || "").toLowerCase()];
        if (mono)
            return Config.url(Config.dataDir + "/icons/" + mono + ".svg");
        const name = n.appIcon || n.desktopEntry || (n.appName || "").toLowerCase();
        if (!name)
            return "";
        if (name.startsWith("/"))
            return "file://" + name;
        if (name.includes("://"))
            return name;
        return Quickshell.iconPath(name, true);
    }

    // "Ahmed (#general, Minecraft)" -> sender "Ahmed", channel "#general"
    function describe(n: var): var {
        const match = (n.summary || "").match(/^(.*?)\s*\((#[^,)]+)(?:,\s*([^)]*))?\)$/);
        return match ? { title: match[1], channel: match[2], server: match[3] || "" }
                     : { title: n.summary || n.appName, channel: "", server: "" };
    }

    function entry(n: var): var {
        const t = n.expireTimeout;
        const info = describe(n);
        return {
            key: n.id,
            app: n.appName || "Notification",
            title: info.title,
            channel: info.channel,
            server: info.server,
            body: (n.body || "").replace(/<[^>]*>/g, ""),
            icon: iconFor(n),
            time: Date.now(),
            timeout: t > 0 ? (t > 100 ? t : t * 1000) : 5000,
            critical: n.urgency === NotificationUrgency.Critical
        };
    }

    function indexOf(model: var, key: int): int {
        for (let i = 0; i < model.count; i++)
            if (model.get(i).key === key)
                return i;
        return -1;
    }

    function put(model: var, data: var) {
        const at = indexOf(model, data.key);
        if (at >= 0)
            model.remove(at);
        model.insert(0, data);
    }

    function upsert(n: var) {
        const data = entry(n);
        now = data.time;
        if (!n.transient) {
            put(historyModel, data);
            while (historyModel.count > 60)
                historyModel.remove(historyModel.count - 1);
        }
        if (Panels.current !== "notifications")
            unread += 1;
        if (!Config.options.doNotDisturb || data.critical) {
            put(popupModel, data);
            while (popupModel.count > 4)
                popupModel.remove(popupModel.count - 1);
        }
    }

    function receive(n: var) {
        const key = n.id;
        objects[key] = n;
        const update = () => root.upsert(n);
        n.bodyChanged.connect(update);
        n.summaryChanged.connect(update);
        n.closed.connect(() => {
            root.hidePopup(key);
            delete root.objects[key];
        });
        upsert(n);
    }

    function hidePopup(key: int) {
        const at = indexOf(popupModel, key);
        if (at >= 0)
            popupModel.remove(at);
    }
    function dismiss(key: int) {
        hidePopup(key);
        const at = indexOf(historyModel, key);
        if (at >= 0)
            historyModel.remove(at);
        const n = objects[key];
        if (n)
            n.dismiss();
    }
    function activate(key: int) {
        const n = objects[key];
        hidePopup(key);
        if (!n)
            return;
        const action = n.actions.find(a => a.identifier === "default");
        if (action)
            action.invoke();
    }
    function clearAll() {
        popupModel.clear();
        historyModel.clear();
        for (const key of Object.keys(objects))
            objects[key].dismiss();
        objects = ({});
        unread = 0;
    }
    function ago(time: real, now: real): string {
        const minutes = Math.floor(Math.max(0, now - time) / 60000);
        if (minutes < 1)
            return "now";
        if (minutes < 60)
            return minutes + "m ago";
        const hours = Math.floor(minutes / 60);
        return hours < 24 ? hours + "h ago" : Math.floor(hours / 24) + "d ago";
    }
}

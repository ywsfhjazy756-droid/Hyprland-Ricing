import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick
import qs.services

// Draws the wallpaper and grows the new one from the center on change.
PanelWindow {
    id: root

    required property var modelData
    screen: modelData

    WlrLayershell.namespace: "kricing-wallpaper"
    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    color: "#111111"

    readonly property string path: Config.options.wallpaper
    readonly property bool animated: path.toLowerCase().endsWith(".gif")

    onPathChanged: change()
    Component.onCompleted: base.source = Config.url(path)

    function change() {
        const url = Config.url(path);
        if (base.source.toString() === "" || !Config.options.animations) {
            base.source = url;
            return;
        }
        grow.stop();
        reveal.width = 0;
        incoming.source = url;
    }

    Image {
        id: base
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: root.width
        asynchronous: true
        visible: !root.animated
    }

    Loader {
        anchors.fill: parent
        active: root.animated && incoming.source.toString() === ""

        sourceComponent: AnimatedImage {
            source: Config.url(root.path)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    ClippingRectangle {
        id: reveal
        readonly property real full: Math.sqrt(root.width * root.width + root.height * root.height)
        anchors.centerIn: parent
        width: 0
        height: width
        radius: width / 2
        color: "transparent"
        visible: width > 0

        Image {
            id: incoming
            x: (reveal.width - width) / 2
            y: (reveal.height - height) / 2
            width: root.width
            height: root.height
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: root.width
            asynchronous: true
            onStatusChanged: {
                if (status === Image.Ready && source.toString() !== "")
                    grow.restart();
                else if (status === Image.Error)
                    base.source = source;
            }
        }
    }

    SequentialAnimation {
        id: grow

        NumberAnimation {
            target: reveal
            property: "width"
            from: 0
            to: reveal.full
            duration: 650
            easing.type: Easing.InOutCubic
        }
        ScriptAction {
            script: {
                base.source = incoming.source;
                reveal.width = 0;
                incoming.source = "";
            }
        }
    }
}

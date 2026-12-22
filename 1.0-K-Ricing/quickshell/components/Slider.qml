import QtQuick
import qs.services

// Thin track with a round knob. Emits moved(0..1); the owner updates `value`.
Item {
    id: root

    property real value: 0
    signal moved(real value)

    implicitWidth: 180
    implicitHeight: 16

    readonly property real shown: Math.max(0, Math.min(1, value))

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 4
        radius: 2
        color: Theme.surfaceActive

        Rectangle {
            width: knob.x + knob.width / 2
            height: parent.height
            radius: 2
            color: Theme.textDim
        }
    }
    Rectangle {
        id: knob
        width: 12
        height: 12
        radius: 6
        color: Theme.accent
        anchors.verticalCenter: parent.verticalCenter
        x: root.shown * (root.width - width)
    }
    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function pick(x: real) {
            root.moved(Math.max(0, Math.min(1, (x - 3 - knob.width / 2) / (root.width - knob.width))));
        }
        onPressed: mouse => pick(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                pick(mouse.x);
        }
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.shown + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}

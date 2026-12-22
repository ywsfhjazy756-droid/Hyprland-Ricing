pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property real micVolume: source && source.audio ? source.audio.volume : 0
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false

    readonly property var outputs: Pipewire.nodes.values.filter(n => !n.isStream && n.isSink && n.audio)
    readonly property var inputs: Pipewire.nodes.values.filter(n => !n.isStream && !n.isSink && n.audio)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.isStream && n.isSink && n.audio)

    // Changes made by our own sliders don't need an on-screen popup.
    property real quietUntil: 0

    PwObjectTracker {
        objects: [root.sink, root.source].filter(Boolean).concat(root.outputs, root.inputs, root.streams)
    }

    function quiet(): bool {
        return Date.now() < quietUntil; // a function: time isn't a binding
    }
    function hush() {
        quietUntil = Date.now() + 600;
    }
    function label(node: var): string {
        return node ? (node.description || node.nickname || node.name) : "No device";
    }
    function setVolume(value: real) {
        if (sink && sink.audio) {
            hush();
            sink.audio.muted = false;
            sink.audio.volume = Math.max(0, Math.min(1, value));
        }
    }
    function toggleMute() {
        if (sink && sink.audio)
            sink.audio.muted = !sink.audio.muted;
    }
    function setMicVolume(value: real) {
        if (source && source.audio) {
            source.audio.muted = false;
            source.audio.volume = Math.max(0, Math.min(1, value));
        }
    }
    function toggleMic() {
        if (source && source.audio)
            source.audio.muted = !source.audio.muted;
    }
    function useSink(node: var) {
        Pipewire.preferredDefaultAudioSink = node;
    }
    function useSource(node: var) {
        Pipewire.preferredDefaultAudioSource = node;
    }
}

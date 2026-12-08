pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Default output and input through PipeWire.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: root.sink?.audio?.volume ?? 0
    readonly property bool muted: root.sink?.audio?.muted ?? false
    readonly property real micVolume: root.source?.audio?.volume ?? 0
    readonly property bool micMuted: root.source?.audio?.muted ?? false
    readonly property string sinkName: root.sink?.name ?? ""

    function setVolume(v) {
        if (root.sink?.audio) {
            root.sink.audio.muted = false;
            root.sink.audio.volume = Math.max(0, Math.min(1.5, v));
        }
    }
    function toggleMute() {
        if (root.sink?.audio)
            root.sink.audio.muted = !root.sink.audio.muted;
    }
    function setMicVolume(v) {
        if (root.source?.audio) {
            root.source.audio.muted = false;
            root.source.audio.volume = Math.max(0, Math.min(1.5, v));
        }
    }
    function toggleMic() {
        if (root.source?.audio)
            root.source.audio.muted = !root.source.audio.muted;
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }
}

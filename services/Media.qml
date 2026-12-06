pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The player worth showing: the one playing, else the last one touched.
Singleton {
    id: root

    property MprisPlayer manual: null
    readonly property MprisPlayer player: {
        const list = Mpris.players.values;
        if (root.manual && list.includes(root.manual))
            return root.manual;
        return list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool present: root.player !== null
    readonly property bool playing: root.player?.isPlaying ?? false
    readonly property string title: root.player?.trackTitle ?? ""
    readonly property string artist: root.player?.trackArtist ?? ""
    readonly property string art: root.player?.trackArtUrl ?? ""
    readonly property string source: root.player?.identity ?? ""
    readonly property real length: root.player?.length ?? 0
    readonly property real position: root.player?.position ?? 0
    readonly property real progress: root.length > 0 ? Math.max(0, Math.min(1, root.position / root.length)) : -1

    function toggle() {
        if (root.player?.canTogglePlaying)
            root.player.togglePlaying();
    }
    function next() {
        if (root.player?.canGoNext)
            root.player.next();
    }
    function previous() {
        if (root.player?.canGoPrevious)
            root.player.previous();
    }
    function seek(ratio) {
        if (root.player?.canSeek && root.length > 0)
            root.player.position = ratio * root.length;
    }
    function time(sec) {
        if (!(sec >= 0))
            return "0:00";
        const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60), s = Math.floor(sec % 60);
        return (h > 0 ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s).padStart(2, "0");
    }

    // MPRIS does not push position updates; ask for them while playing.
    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: root.player?.positionChanged()
    }
}

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// The player worth showing: the one you picked, else the one playing, else
// the first. Every player is listed too, so a view can offer the choice.
Singleton {
    id: root

    property MprisPlayer manual: null
    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: {
        const list = root.players;
        if (root.manual && list.includes(root.manual))
            return root.manual;
        return list.find(p => p.isPlaying) ?? list[0] ?? null;
    }
    readonly property bool present: root.player !== null
    readonly property bool playing: root.player?.isPlaying ?? false
    readonly property string title: root.player?.trackTitle ?? ""
    readonly property string artist: root.player?.trackArtist ?? ""
    readonly property string album: root.player?.trackAlbum ?? ""
    readonly property string art: root.player?.trackArtUrl ?? ""
    readonly property string source: root.player?.identity ?? ""
    readonly property string desktopEntry: root.player?.desktopEntry ?? ""
    readonly property real length: root.player?.length ?? 0
    readonly property real position: root.player?.position ?? 0
    readonly property real progress: root.length > 0 ? Math.max(0, Math.min(1, root.position / root.length)) : -1
    readonly property bool canSeek: (root.player?.canSeek ?? false) && (root.player?.positionSupported ?? true) && root.length > 0
    readonly property bool canShuffle: root.player?.shuffleSupported ?? false
    readonly property bool shuffle: root.player?.shuffle ?? false
    readonly property bool canLoop: root.player?.loopSupported ?? false
    // "none", "track" or "playlist"
    readonly property string loop: {
        const s = root.player?.loopState;
        if (s === MprisLoopState.Track)
            return "track";
        if (s === MprisLoopState.Playlist)
            return "playlist";
        return "none";
    }
    // Counts up with every new song, so the cards can play their change.
    property int trackSerial: 0

    onTitleChanged: root.trackSerial++

    function choose(p) {
        root.manual = p;
    }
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
        if (root.canSeek)
            root.player.position = Math.max(0, Math.min(1, ratio)) * root.length;
    }
    function seekBy(seconds) {
        if (root.canSeek)
            root.player.position = Math.max(0, Math.min(root.length, root.position + seconds));
    }
    function toggleShuffle() {
        if (root.canShuffle)
            root.player.shuffle = !root.player.shuffle;
    }
    // None → whole list → this song → none, as most players order them.
    function cycleLoop() {
        if (!root.canLoop)
            return;
        const s = root.player.loopState;
        root.player.loopState = s === MprisLoopState.None ? MprisLoopState.Playlist : (s === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None);
    }
    function time(sec) {
        if (!(sec >= 0))
            return "0:00";
        const h = Math.floor(sec / 3600), m = Math.floor(sec % 3600 / 60), s = Math.floor(sec % 60);
        return (h > 0 ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s).padStart(2, "0");
    }
    // A player's icon from its desktop entry, or "" when there is none.
    function iconFor(p) {
        const entry = p?.desktopEntry ?? "";
        return entry !== "" ? Quickshell.iconPath(entry, true) : "";
    }

    // MPRIS does not push position updates; ask for them while playing.
    Timer {
        interval: 1000
        repeat: true
        running: root.playing
        onTriggered: root.player?.positionChanged()
    }
}

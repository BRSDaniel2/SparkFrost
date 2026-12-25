pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "Lyrics.js" as Words
import "../common"

// The words of the song that plays, in time with it. Off unless turned on
// (Settings → Sound → Lyrics): a song's title and artist go to lrclib.net to
// find them (lyrics.py). Titles from a browser are left out unless allowed
// apart, since a tab can play anything. Nothing is asked while titles are
// hidden, in game mode, or while no view shows the words.
Singleton {
    id: root

    readonly property bool on: Settings.o.lyrics && !Media.hidden && !ShellState.safe && !ShellState.quiet && !ShellState.retired
    // The views that show the words now.
    property var watchers: []
    function hold(who, on) {
        const rest = root.watchers.filter(w => w !== who);
        if (on)
            rest.push(who);
        if (rest.length !== root.watchers.length)
            root.watchers = rest;
    }
    readonly property bool active: root.on && root.watchers.length > 0 && Media.present

    // "" | "search" | "synced" | "plain" | "instrumental" | "none" |
    // "offline" | "browser" (left out on purpose)
    property string state: ""
    property var lines: []
    property bool ofYours: false
    // The line sung now, and how long it lasts from here (ms, 0 unknown).
    property int index: -1
    property real span: 0
    readonly property string line: root.state === "synced" && root.index >= 0 ? root.lines[root.index]?.[1] ?? "" : ""

    readonly property string cache: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/sparkfrost/lyrics"
    readonly property string own: Settings.dir + "/lyrics"
    readonly property string script: String(Qt.resolvedUrl("lyrics.py")).replace("file://", "")
    readonly property var player: Media.player
    readonly property bool web: Media.isBrowser(root.player)
    // What was looked for last: the same song is not asked for twice.
    property string asked: ""
    readonly property string song: root.active ? Media.track + "\u0001" + Settings.o.lyricsWeb : ""

    onSongChanged: {
        if (root.song === "" || root.song === root.asked && root.state !== "offline")
            return root.follow();
        root.asked = "";
        root.state = "";
        root.lines = [];
        root.index = -1;
        settle.restart();
    }
    // Songs skipped in a row are not all asked for, and a length comes late.
    Timer {
        id: settle
        interval: 1100
        onTriggered: root.look()
    }
    function look() {
        if (root.song === "" || !root.player)
            return;
        const p = root.player, title = String(p.trackTitle ?? ""), length = Media.length;
        root.asked = root.song;
        root.index = -1;
        // A broadcast or an hour's recording is not a song.
        if (title === "" || Media.isLive(p) || length > 1200) {
            root.state = "none";
            return;
        }
        if (root.web && !Settings.o.lyricsWeb && !Words.musicSite(Media.siteFor(p))) {
            root.state = "browser";
            return;
        }
        const page = String(p.metadata?.["xesam:url"] ?? "");
        let file = "";
        if (page.startsWith("file:///")) {
            try {
                file = decodeURIComponent(page.slice(7));
            } catch (e) {}
        }
        const pairs = Words.pairs(title, p.trackArtist, root.web);
        const mine = root.song;
        root.state = "search";
        finder.run(["python3", "-I", root.script, "get", root.cache, root.own, file, String(Math.round(length))].concat(...pairs), out => {
            if (mine !== root.asked)
                return;
            let got = null;
            try {
                got = JSON.parse(out);
            } catch (e) {}
            root.lines = Array.isArray(got?.lines) ? got.lines : [];
            root.ofYours = got?.from === "file";
            root.state = got?.kind ?? "offline";
            root.follow();
        });
    }
    function retry() {
        root.asked = "";
        root.look();
    }

    // ── In time. The next line's own moment is waited for, so nothing runs
    // between two lines; a seek or a pause sets it right.
    function follow() {
        beat.stop();
        if (!root.active || root.state !== "synced" || !root.player)
            return;
        const now = root.player.position * 1000 - Settings.o.lyricsShift;
        const i = Words.lineAt(root.lines, now);
        const next = root.lines[i + 1];
        root.span = next ? next[0] - now : 0;
        if (i !== root.index)
            root.index = i;
        if (next && Media.playing)
            beat.start(Math.max(15, Math.min(4000, next[0] - now + 5)));
    }
    Timer {
        id: beat
        function start(ms) {
            beat.interval = ms;
            beat.restart();
        }
        onTriggered: root.follow()
    }
    Connections {
        target: root.active ? root.player : null
        ignoreUnknownSignals: true
        function onPositionChanged() {
            root.follow();
        }
        function onIsPlayingChanged() {
            root.follow();
        }
    }
    function seekTo(i) {
        const at = root.lines[i]?.[0] ?? -1;
        if (at < 0 || !Media.canSeek)
            return;
        Media.seek((at + Settings.o.lyricsShift + 20) / 1000 / Media.length);
        Qt.callLater(root.follow);
    }
    Connections {
        target: Settings.o
        function onLyricsShiftChanged() {
            root.follow();
        }
        // Turned off: what was kept goes too.
        function onLyricsChanged() {
            if (Settings.o.lyrics)
                return;
            root.asked = "";
            root.state = "";
            root.lines = [];
            root.index = -1;
            cleaner.run(["python3", "-I", root.script, "clear", root.cache], null);
        }
    }
    Cmd {
        id: finder
    }
    Cmd {
        id: cleaner
    }
}

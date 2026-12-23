pragma Singleton
import QtQuick
import Quickshell
import "../common"

// What the bar shows between its groups (Settings → Bar, `barScene`): the
// "land"scape, the "sound", "both", or "auto", the sound while something
// plays and the landscape in the quiet. One value for every bar, so two
// screens turn together.
Singleton {
    id: root

    readonly property string mode: ["land", "sound", "both"].includes(Settings.o.barScene) ? Settings.o.barScene : "auto"
    // Stays through the gap between two songs.
    property bool held: Media.playing
    readonly property bool playing: Media.playing
    onPlayingChanged: {
        if (root.playing) {
            rest.stop();
            root.held = true;
        } else {
            rest.restart();
        }
    }
    Timer {
        id: rest
        interval: 4000
        onTriggered: root.held = false
    }
    readonly property bool turned: root.mode === "sound" || (root.mode === "auto" && root.held && Settings.o.reaction !== "off")

    // How much of the landscape is there, 0..1, and of the sound.
    property real land: root.turned ? 0 : 1
    Behavior on land {
        enabled: Theme.live
        NumberAnimation {
            duration: 1600
            easing.type: Easing.InOutSine
        }
    }
    readonly property real wave: root.mode === "both" ? 1 : 1 - root.land
}

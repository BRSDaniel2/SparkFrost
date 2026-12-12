pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// One clock for every slow ornament that never stops (the stardust, the
// Terminal star's ring and crescent, the active workspace's ring): they all
// move on the same tick, at the ambient frame rate (Settings → Animations,
// 30 fps unless set), so at rest the bar draws that many frames a second
// and not one per refresh of a 240 Hz screen. A ring turning once in 9 s
// moves well under a pixel per tick at 30 fps. Nothing ticks while nothing
// uses it, with animations off, or in game mode.
Singleton {
    id: root

    // Seconds, wrapping every hour.
    property real t: 0
    property int users: 0
    readonly property int fps: Math.max(10, Math.min(60, Settings.o.ambientFps))

    function use(on) {
        root.users = Math.max(0, root.users + (on ? 1 : -1));
    }

    Timer {
        interval: Math.round(1000 / root.fps)
        repeat: true
        running: root.users > 0 && Theme.k > 0
        onTriggered: root.t = (root.t + interval / 1000) % 3600
    }
}

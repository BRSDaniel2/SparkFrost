pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland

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
    readonly property int fps: Math.max(10, Math.min(60, Settings.o.ambientFps))

    // Who wants the clock, by object. Asking twice counts once, so an item
    // that comes alive while it is being made (and says so twice) cannot
    // keep the clock running after it lets go.
    property var holders: []
    readonly property int users: root.holders.length
    function hold(who, on) {
        const i = root.holders.indexOf(who);
        if (on && i < 0)
            root.holders = root.holders.concat([who]);
        else if (!on && i >= 0)
            root.holders = root.holders.filter(h => h !== who);
    }

    // At rest every endless motion stands still (Theme.live goes false): a
    // minute with no input from you (or the screen locked or off) while
    // nothing plays, or a window full screen on every screen. Music keeps it
    // moving, since the bar dances to it. Like Ryoku's own bars, nothing
    // redraws while nobody can see it move. Settings → Animations.
    IdleMonitor {
        id: idle
        enabled: Settings.o.idleRest
        respectInhibitors: true
        timeout: 60
    }
    readonly property bool resting: Settings.o.idleRest && ((idle.isIdle && !ShellState.playing) || ShellState.covered)

    Timer {
        interval: Math.round(1000 / root.fps)
        repeat: true
        running: root.users > 0 && Theme.live
        onTriggered: root.t = (root.t + interval / 1000) % 3600
    }
}

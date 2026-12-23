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
    // Without music the motion is slow (stars breathing, dust drifting, a
    // ring turning once in 9 s): two thirds of the frames look the same and
    // save a third of the work. With music the bar dances at the full rate.
    readonly property int quietFps: Math.max(15, Math.round(root.fps * 2 / 3))
    // An open panel moves at the full rate too.
    readonly property int rate: ShellState.playing || ShellState.panelOpen || ShellState.settingsOpen ? root.fps : root.quietFps

    // A brief flash now and then, on this clock: in every `period` seconds
    // one flash of `length` seconds, each at its own moment of the period
    // (from the period's number and `seed`), so it never feels timed. Gives
    // the flash's progress 0..1, or -1 between flashes. Animators would play
    // it at the screen's full rate (240 frames a second on a 240 Hz screen);
    // here it costs the clock's ticks only.
    function flashAt(t, period, length, seed) {
        const tt = t + seed * 97;
        const k = Math.floor(tt / period);
        const r = Math.abs(Math.sin(k * 12.9898 + seed * 78.233) * 43758.5453) % 1;
        const u = (tt - k * period - r * Math.max(0, period - length)) / length;
        return u >= 0 && u < 1 ? u : -1;
    }
    function easeOut(x) {
        const c = Math.max(0, Math.min(1, x));
        return 1 - Math.pow(1 - c, 3);
    }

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

    // Game mode stops every ornament but the ones that ask to go on slowly
    // (Pulse.gentle: the engraved bar's sky), at a dozen frames a second.
    readonly property int gentleFps: 12
    readonly property bool gentle: Theme.k > 0 && ShellState.quiet && !ShellState.safe && !root.resting && Settings.o.gameSky

    Timer {
        interval: Math.round(1000 / (Theme.live ? root.rate : root.gentleFps))
        repeat: true
        running: root.users > 0 && (Theme.live || root.gentle)
        onTriggered: root.t = (root.t + interval / 1000) % 3600
    }
}

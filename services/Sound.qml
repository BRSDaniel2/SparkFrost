pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// What the ornaments hear, worked out once for all of them: sixteen bands
// that rise at once and fall slowly, their peaks, the bass, and each beat
// as it runs out. It steps on the ambient clock's tick, and only while
// something shown holds it, so a faster feed never draws more frames.
Singleton {
    id: root

    property vector4d l0
    property vector4d l1
    property vector4d l2
    property vector4d l3
    property vector4d p0
    property vector4d p1
    property vector4d p2
    property vector4d p3
    // The same bands as a list, for items that want just one.
    property var bands: root.zeros()
    property real bass: 0
    // 0 at rest .. 1 with sound.
    property real act: 0
    // How far the last beat has run, 0..1; below 0, none.
    property real beat: -1
    property real glow: 0

    // Who listens. `ask` also keeps the spectrum coming where the bar's own
    // reaction is off (a panel does).
    property var holders: []
    property var askers: []
    function hold(who, on, ask) {
        const has = root.holders.includes(who);
        if (on && !has)
            root.holders = root.holders.concat([who]);
        else if (!on && has)
            root.holders = root.holders.filter(h => h !== who);
        const asks = root.askers.includes(who);
        if (on && ask && !asks) {
            root.askers = root.askers.concat([who]);
            Cava.watch(true);
        } else if (!on && asks) {
            root.askers = root.askers.filter(h => h !== who);
            Cava.watch(false);
        }
    }

    function zeros() {
        return new Array(16).fill(0);
    }
    property var peaks: root.zeros()
    property var falls: root.zeros()
    property real mean: 0
    property real since: 1
    property real lastT: -1

    Connections {
        target: AmbientClock
        enabled: root.holders.length > 0
        function onTChanged() {
            let dt = root.lastT < 0 ? 0.033 : AmbientClock.t - root.lastT;
            root.lastT = AmbientClock.t;
            root.step(dt < 0 || dt > 0.2 ? 0.033 : dt);
        }
    }

    function step(dt) {
        const l = Cava.levels, n = l?.length ?? 0;
        const playing = n > 0 && Media.playing;
        // Nothing heard and all settled: leave every value alone.
        if (!playing && root.act === 0 && root.beat < 0)
            return;
        const gain = Settings.o.sensitivity / 100;
        // Settings → Sound → smoothing: how much of a fall is kept.
        const keep = Math.pow(0.55 + 0.4 * Settings.o.smoothing / 100, dt * 30);
        // Lifted a little, so quiet passages still show.
        const b = new Array(16), p = root.peaks, f = root.falls;
        for (let i = 0; i < 16; i++) {
            const v = playing ? Math.min(1, 1.2 * Math.pow(Math.max(0, (l[Math.min(n - 1, Math.floor(i * n / 16))] || 0) * gain), 0.75)) : 0;
            const old = root.bands[i];
            b[i] = v > old ? old + (v - old) * 0.75 : Math.max(v, old * keep);
            if (b[i] >= p[i]) {
                p[i] = b[i];
                f[i] = 0;
            } else {
                f[i] += dt * 1.6;
                p[i] = Math.max(b[i], p[i] - f[i] * dt);
            }
        }
        root.bands = b;
        root.l0 = Qt.vector4d(b[0], b[1], b[2], b[3]);
        root.l1 = Qt.vector4d(b[4], b[5], b[6], b[7]);
        root.l2 = Qt.vector4d(b[8], b[9], b[10], b[11]);
        root.l3 = Qt.vector4d(b[12], b[13], b[14], b[15]);
        root.p0 = Qt.vector4d(p[0], p[1], p[2], p[3]);
        root.p1 = Qt.vector4d(p[4], p[5], p[6], p[7]);
        root.p2 = Qt.vector4d(p[8], p[9], p[10], p[11]);
        root.p3 = Qt.vector4d(p[12], p[13], p[14], p[15]);

        const low = (b[0] + b[1] + b[2]) / 3;
        root.bass = low;
        const goal = playing ? 1 : 0;
        const act = root.act + (goal - root.act) * Math.min(1, dt * 4);
        root.act = Math.abs(goal - act) < 0.004 ? goal : act;

        // A beat is the bass jumping above its own recent average.
        root.since += dt;
        if (playing && root.since > 0.26 && low > 0.16 && low > root.mean * 1.22) {
            root.since = 0;
            root.beat = 0;
            root.glow = Math.min(1, 0.45 + low * 0.7);
        } else if (root.beat >= 0) {
            const next = root.beat + dt / 0.85;
            root.beat = next >= 1 ? -1 : next;
        }
        root.mean += (low - root.mean) * Math.min(1, dt * 3);
    }
}

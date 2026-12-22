import QtQuick

// The life between the bar's islands. It never stands still: at rest the
// stars breathe and the dust drifts; with music it follows the sound.
// Modes: stardust, constellation, rings, rays, crystals, spectrum.
//
// One shader draws it. Below 60 fps it moves on the shared ambient clock
// and takes the sound (sixteen numbers) on the same tick; at 60 its clock
// runs on the render thread and the sound arrives with each update of the
// audio feed.
ShaderEffect {
    id: root

    property var levels: []
    property string mode: "stardust"

    // Uniforms
    property real time: 0
    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real kind: ({
            stardust: 0,
            constellation: 1,
            rings: 2,
            rays: 3,
            crystals: 4,
            spectrum: 5
        })[root.mode] ?? 0
    readonly property real idle: Settings.o.ambience / 100
    property real energy: 0
    property real pulse: 0
    property real seed: Math.round(Math.random() * 1000)
    property color accent: Theme.accent
    property color warm: "#ffc78c"
    property vector4d bandsA: Qt.vector4d(0, 0, 0, 0)
    property vector4d bandsB: Qt.vector4d(0, 0, 0, 0)
    property vector4d bandsC: Qt.vector4d(0, 0, 0, 0)
    property vector4d bandsD: Qt.vector4d(0, 0, 0, 0)

    property real beats: 0
    property real bass: 0

    property real slowEnergy: 0
    property real lastBeat: 0
    // The clock's time of the beat that is fading; -1 for none.
    property real beatAt: -1

    fragmentShader: Qt.resolvedUrl("../shaders/ambience.frag.qsb")

    function feed() {
        const l = root.levels;
        const n = l ? l.length : 0;
        const s = Settings.o.sensitivity / 100;
        let e = 0;
        if (n > 0) {
            const m = Math.min(n, 10);
            for (let i = 0; i < m; i++)
                e += l[i];
            e = Math.min(1, e / m * 1.5 * s);
        }
        root.energy += (e - root.energy) * 0.45;
        root.slowEnergy += (e - root.slowEnergy) * 0.06;

        // A beat is the energy jumping above its own recent average.
        const now = Date.now();
        if (n > 0 && root.energy > 0.12 && root.energy > root.slowEnergy * 1.3 && now - root.lastBeat > 220) {
            root.lastBeat = now;
            root.beats = (root.beats + 1) % 997;
            // On the clock the ticks below fade it; an animator restarted on
            // every beat would draw the bar at the screen's full rate for as
            // long as music plays.
            if (root.ticking)
                root.beatAt = AmbientClock.t;
            else
                beat.restart();
        }

        const b = new Array(16);
        for (let i = 0; i < 16; i++)
            b[i] = n > 0 ? Math.min(1, l[Math.min(n - 1, Math.floor(i * n / 16))] * s) : 0;
        root.bandsA = Qt.vector4d(b[0], b[1], b[2], b[3]);
        root.bandsB = Qt.vector4d(b[4], b[5], b[6], b[7]);
        root.bandsC = Qt.vector4d(b[8], b[9], b[10], b[11]);
        root.bandsD = Qt.vector4d(b[12], b[13], b[14], b[15]);
        const lows = (b[0] + b[1] + b[2]) / 3;
        root.bass = lows > root.bass ? lows : root.bass * 0.85 + lows * 0.15;
    }

    // Below 60 fps the sound is taken on the clock's tick, so a faster feed
    // (Ryoku's analysis, or cava) does not make the bar draw more frames.
    // Hidden, it takes none: its pulse would still run, and one animator
    // anywhere keeps the whole bar drawing at the screen's full rate.
    onLevelsChanged: if (root.alive && !root.ticking)
        root.feed()
    Connections {
        target: AmbientClock
        enabled: root.ticking
        function onTChanged() {
            root.feed();
            if (root.beatAt < 0)
                return;
            let dt = AmbientClock.t - root.beatAt;
            if (dt < 0)
                dt += 3600;
            const u = Theme.k > 0 ? dt / (0.76 * Theme.k) : 1;
            root.pulse = 1 - AmbientClock.easeOut(u);
            if (u >= 1)
                root.beatAt = -1;
        }
    }

    // When the music stops the feed goes quiet: let the energy settle (on
    // the clock's tick the feed above does it).
    Timer {
        interval: 50
        repeat: true
        running: !root.ticking && root.visible && (root.levels?.length ?? 0) === 0 && root.energy > 0.004
        onTriggered: {
            root.energy *= 0.8;
            root.slowEnergy *= 0.9;
            root.bass *= 0.8;
        }
    }

    // The clock: at 60 fps a render-thread animator; below that (30 by
    // default) the shared ambient clock, the same tick as the bar's other
    // ornaments, so the bar draws that many frames at rest and no more.
    readonly property int fps: Math.max(10, Settings.o.ambientFps)
    readonly property bool alive: root.visible && Theme.live
    readonly property bool ticking: root.alive && root.fps < 60
    onTickingChanged: AmbientClock.hold(root, root.ticking)
    Component.onCompleted: AmbientClock.hold(root, root.ticking)
    Component.onDestruction: AmbientClock.hold(root, false)
    Binding {
        target: root
        property: "time"
        value: AmbientClock.t
        when: root.ticking
    }

    UniformAnimator {
        target: root
        uniform: "time"
        from: 0
        to: 3600
        duration: 3600000
        loops: Animation.Infinite
        running: root.alive && root.fps >= 60
    }

    UniformAnimator {
        id: beat
        target: root
        uniform: "pulse"
        from: 1
        to: 0
        duration: Math.max(1, Math.round(760 * Theme.k))
        easing.type: Easing.OutCubic
    }
}

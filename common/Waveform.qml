import QtQuick

// The signature: a hairline carrying four-point stars whose height follows
// the sound. Fast rise, slow fall, like a VU needle.
//
// A shader draws the shape, the glow and the breath at rest. The star
// heights are smoothed here, only when the sound changes (about 30 times a
// second) and while they settle; at rest nothing runs but the render-thread
// clock.
ShaderEffect {
    id: root

    // Raw levels 0..1 (any count), resampled to `stars` (at most 16).
    property var levels: []
    property int stars: 7
    property real amp: height * 0.5
    property color color: Theme.accent
    property color restColor: Theme.alpha(Theme.text1, 0.22)
    // 0..1 splits the line into a lit part (played) and a dim part; -1 = all lit.
    property real progress: -1
    property bool glow: true
    property real sensitivity: Settings.o.sensitivity / 100
    property real smoothing: Settings.o.smoothing / 100

    // Uniforms
    property real time: 0
    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real count: Math.max(1, Math.min(16, root.stars))
    readonly property real idle: Settings.o.ambience / 100 * 1.6
    readonly property real live: (root.levels?.length ?? 0) > 0 ? 1 : 0
    readonly property real glowAmount: root.glow ? 1 : 0
    property vector4d lv0: Qt.vector4d(0, 0, 0, 0)
    property vector4d lv1: Qt.vector4d(0, 0, 0, 0)
    property vector4d lv2: Qt.vector4d(0, 0, 0, 0)
    property vector4d lv3: Qt.vector4d(0, 0, 0, 0)

    property var cur: []
    property bool settled: true

    fragmentShader: Qt.resolvedUrl("../shaders/wave.frag.qsb")

    function target(i) {
        const src = root.levels;
        const n = root.count;
        if (!src || src.length === 0)
            return 0;
        const a = Math.floor(i * src.length / n);
        const b = Math.max(a + 1, Math.floor((i + 1) * src.length / n));
        let sum = 0;
        for (let j = a; j < b && j < src.length; j++)
            sum += src[j];
        const u = n > 1 ? i / (n - 1) : 0.5;
        const centre = 0.35 + 0.65 * Math.exp(-Math.pow((u - 0.5) / 0.32, 2));
        return Math.min(1, sum / (b - a) * root.sensitivity * centre);
    }

    // One smoothing step at the feed rate (~30 Hz).
    function step() {
        const n = root.count;
        const next = root.cur.length === n ? root.cur.slice() : new Array(n).fill(0);
        const up = 1 - Math.pow(root.smoothing * 0.5, 2);
        const down = 1 - Math.pow(root.smoothing * 0.94, 2);
        let moved = false;
        for (let i = 0; i < n; i++) {
            const d = root.target(i) - next[i];
            next[i] += d * (d > 0 ? up : down);
            if (Math.abs(d) > 0.002)
                moved = true;
        }
        root.cur = next;
        root.settled = !moved;
        const v = i => next[i] ?? 0;
        root.lv0 = Qt.vector4d(v(0), v(1), v(2), v(3));
        root.lv1 = Qt.vector4d(v(4), v(5), v(6), v(7));
        root.lv2 = Qt.vector4d(v(8), v(9), v(10), v(11));
        root.lv3 = Qt.vector4d(v(12), v(13), v(14), v(15));
    }

    onLevelsChanged: root.step()
    onStarsChanged: root.step()

    // After the sound stops, let the stars come down.
    Timer {
        interval: 33
        repeat: true
        running: root.visible && root.live === 0 && !root.settled
        onTriggered: root.step()
    }

    readonly property int fps: Math.max(10, Settings.o.ambientFps)
    readonly property bool alive: root.visible && Theme.k > 0

    UniformAnimator {
        target: root
        uniform: "time"
        from: 0
        to: 3600
        duration: 3600000
        loops: Animation.Infinite
        running: root.alive && root.fps >= 60
    }
    Timer {
        interval: Math.round(1000 / root.fps)
        repeat: true
        running: root.alive && root.fps < 60
        onTriggered: root.time = (root.time + interval / 1000) % 3600
    }
}

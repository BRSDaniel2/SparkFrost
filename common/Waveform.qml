import QtQuick
import qs.common

// The signature: a hairline carrying four-point stars whose height follows
// the sound. Fast rise, slow fall, like a VU needle. Drawn as one continuous
// shape so it never steps.
Canvas {
    id: root

    // Raw levels 0..1 (any count); resampled to `stars`.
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

    property var cur: []
    property bool settled: false

    renderStrategy: Canvas.Cooperative
    antialiasing: true

    function target(i) {
        const src = root.levels;
        if (!src || src.length === 0) {
            // At rest the stars breathe slowly instead of lying flat.
            const tt = Date.now() / 1000;
            return (0.10 + 0.08 * Math.sin(tt * 0.9 + i * 1.3)) * Settings.o.ambience / 100 * 1.6;
        }
        const a = Math.floor(i * src.length / root.stars);
        const b = Math.max(a + 1, Math.floor((i + 1) * src.length / root.stars));
        let sum = 0;
        for (let j = a; j < b && j < src.length; j++)
            sum += src[j];
        const u = root.stars > 1 ? i / (root.stars - 1) : 0.5;
        const centre = 0.35 + 0.65 * Math.exp(-Math.pow((u - 0.5) / 0.32, 2));
        return Math.min(1, sum / (b - a) * root.sensitivity * centre);
    }

    function step() {
        const n = root.stars;
        if (root.cur.length !== n)
            root.cur = new Array(n).fill(0);
        const up = 1 - root.smoothing * 0.5;
        const down = 1 - root.smoothing * 0.94;
        let moved = false;
        const next = root.cur.slice();
        for (let i = 0; i < n; i++) {
            const t = root.target(i);
            const d = t - next[i];
            next[i] += d * (d > 0 ? up : down);
            if (Math.abs(d) > 0.002)
                moved = true;
        }
        root.cur = next;
        if (moved || !root.settled) {
            root.settled = !moved;
            root.requestPaint();
        }
    }

    onLevelsChanged: root.settled = false
    onWidthChanged: root.requestPaint()
    onColorChanged: root.requestPaint()
    onProgressChanged: root.requestPaint()

    FrameAnimation {
        running: root.visible && !root.settled
        onTriggered: root.step()
    }

    Timer {
        // Keep stepping while levels arrive, even if the frame clock idles.
        interval: 33
        repeat: true
        running: root.visible && Theme.k > 0
        onTriggered: root.settled = false
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const w = width, h = height, n = root.stars, cy = h / 2;
        if (w <= 0 || n <= 0)
            return;
        const lv = root.cur.length === n ? root.cur : new Array(n).fill(0);
        const env = (s, low) => {
            let hh = 0.6;
            for (let i = 0; i < n; i++) {
                const a = Math.max(0.08, lv[i]);
                const span = (0.026 + 0.058 * a) * w;
                const d = Math.abs(s - (i + 0.5) / n * w) / span;
                if (d < 1) {
                    const k = low ? 0.6 + 0.3 * Math.abs(Math.sin(i * 2.3)) : 1;
                    hh = Math.max(hh, a * root.amp * k * Math.pow(1 - d, 3.4));
                }
            }
            return hh;
        };
        const path = () => {
            ctx.beginPath();
            for (let s = 0; s <= w; s += 1.5)
                ctx.lineTo(s, cy - env(s, false));
            for (let s = w; s >= 0; s -= 1.5)
                ctx.lineTo(s, cy + env(s, true));
            ctx.closePath();
        };
        const split = root.progress >= 0 ? Math.max(0, Math.min(1, root.progress)) * w : w;
        if (split < w) {
            ctx.save();
            ctx.beginPath();
            ctx.rect(split, 0, w - split, h);
            ctx.clip();
            ctx.fillStyle = root.restColor;
            path();
            ctx.fill();
            ctx.restore();
        }
        ctx.save();
        ctx.beginPath();
        ctx.rect(0, 0, split, h);
        ctx.clip();
        ctx.fillStyle = root.color;
        if (root.glow) {
            ctx.shadowColor = root.color;
            ctx.shadowBlur = 6;
        }
        path();
        ctx.fill();
        ctx.restore();
    }
}

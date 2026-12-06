import QtQuick
import qs.common

// Stardust drifting through the gaps between bar islands. It speeds up and
// brightens with the music; at rest it barely moves.
Canvas {
    id: root

    property var levels: []
    property int count: 26
    property var dots: []
    readonly property real energy: {
        const l = root.levels;
        if (!l || l.length === 0)
            return 0;
        let s = 0;
        for (let i = 0; i < l.length; i++)
            s += l[i];
        return Math.min(1, s / l.length * 1.6 * Settings.o.sensitivity / 100);
    }

    renderStrategy: Canvas.Cooperative

    function seed() {
        const out = [];
        for (let i = 0; i < root.count; i++)
            out.push({
                x: Math.random(),
                y: 0.15 + Math.random() * 0.7,
                s: 0.4 + Math.random(),
                p: Math.random() * 6.28
            });
        root.dots = out;
    }

    Component.onCompleted: seed()

    FrameAnimation {
        id: frames
        running: root.visible
        onTriggered: {
            const dt = Math.min(0.05, frames.frameTime);
            const e = root.energy;
            for (const d of root.dots)
                d.x = (d.x + dt * 0.03 * d.s * (1 + e * 4)) % 1;
            root.requestPaint();
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const t = Date.now() / 1000, e = root.energy;
        for (const d of root.dots) {
            const a = (0.18 + 0.45 * (0.5 + 0.5 * Math.sin(t * 2 + d.p)) * (0.35 + e));
            ctx.fillStyle = Qt.rgba(0.933, 0.941, 0.961, Math.min(0.9, a));
            ctx.beginPath();
            ctx.arc(d.x * width, d.y * height, d.s * (1 + e * 0.7), 0, 6.283);
            ctx.fill();
        }
    }
}

import QtQuick
import qs.common

// The life between the bar's islands. It never stands still: at rest the
// stars breathe and the dust drifts; with music it follows the sound.
// Modes: stardust, constellation, rings, rays, crystals, spectrum.
Canvas {
    id: root

    property var levels: []
    property string mode: "stardust"
    property color accent: Theme.accent
    readonly property bool live: root.levels && root.levels.length > 0
    readonly property real idle: Settings.o.ambience / 100

    property real t: 0
    property real energy: 0
    property real slowEnergy: 0
    property real lastBeat: 0
    property real nextIdle: 0
    property var dust: []
    property var fx: []

    renderStrategy: Canvas.Cooperative

    function rand(a, b) {
        return a + Math.random() * (b - a);
    }

    function levelEnergy() {
        const l = root.levels;
        if (!l || l.length === 0)
            return 0;
        let s = 0;
        const n = Math.min(l.length, 10);
        for (let i = 0; i < n; i++)
            s += l[i];
        return Math.min(1, s / n * 1.5 * Settings.o.sensitivity / 100);
    }

    function spawn(beat) {
        const w = root.width, h = root.height, cy = h / 2;
        switch (root.mode) {
        case "stardust":
        case "constellation":
            root.fx.push({
                k: "star",
                x: rand(6, w - 6),
                y: cy + rand(-h * 0.32, h * 0.32),
                r: rand(3, 6) * (beat ? 1.25 : 0.85),
                life: 1,
                decay: beat ? 0.9 : 0.55
            });
            break;
        case "rings":
            root.fx.push({
                k: "ring",
                x: rand(w * 0.2, w * 0.8),
                y: cy,
                r: 2,
                life: 1,
                decay: beat ? 1.1 : 0.6,
                grow: beat ? 38 : 22
            });
            break;
        case "rays":
            root.fx.push({
                k: "ray",
                x: -40,
                y: cy + rand(-h * 0.25, h * 0.25),
                len: rand(30, 70),
                v: rand(160, 320) * (beat ? 1.4 : 0.8),
                warm: Math.random() < 0.35,
                life: 1
            });
            break;
        case "crystals":
            root.fx.push({
                k: "shard",
                x: rand(8, w - 8),
                y: cy,
                hgt: rand(10, h * 0.85) * (beat ? 1 : 0.6),
                wid: rand(3, 7),
                life: 1,
                decay: beat ? 1.2 : 0.7
            });
            break;
        }
    }

    function step(dt) {
        root.t += dt;
        const e = root.levelEnergy();
        root.energy += (e - root.energy) * Math.min(1, dt * 18);
        root.slowEnergy += (e - root.slowEnergy) * Math.min(1, dt * 1.5);

        // Beat: energy jumps above its own recent average.
        if (root.live && root.energy > 0.12 && root.energy > root.slowEnergy * 1.3 && root.t - root.lastBeat > 0.22) {
            root.lastBeat = root.t;
            const n = 1 + Math.round(root.energy * 3);
            for (let i = 0; i < n; i++)
                root.spawn(true);
        }
        // At rest a slow pulse keeps the scene alive.
        if (root.idle > 0 && root.t > root.nextIdle) {
            root.nextIdle = root.t + rand(0.6, 1.8) / Math.max(0.2, root.idle);
            root.spawn(false);
        }

        // Dust drifts along the line, faster with the music.
        const want = Math.round(root.width / 9 * (0.4 + root.idle * 0.6));
        while (root.dust.length < want)
            root.dust.push({
                x: Math.random(),
                y: rand(0.18, 0.82),
                s: rand(0.4, 1.3),
                p: rand(0, 6.28)
            });
        if (root.dust.length > want)
            root.dust.length = want;
        for (const d of root.dust)
            d.x = (d.x + dt * 0.025 * d.s * (1 + root.energy * 5)) % 1;

        for (const f of root.fx) {
            if (f.k === "ray") {
                f.x += f.v * dt;
                if (f.x - f.len > root.width)
                    f.life = 0;
            } else {
                f.life -= dt * f.decay;
                if (f.k === "ring")
                    f.r += dt * f.grow;
            }
        }
        root.fx = root.fx.filter(f => f.life > 0).slice(-40);
    }

    FrameAnimation {
        id: frames
        running: root.visible && root.mode !== "off" && Theme.k > 0
        onTriggered: {
            root.step(Math.min(0.05, frames.frameTime));
            root.requestPaint();
        }
    }

    function star(ctx, x, y, r) {
        ctx.beginPath();
        ctx.moveTo(x, y - r);
        ctx.quadraticCurveTo(x, y, x + r, y);
        ctx.quadraticCurveTo(x, y, x, y + r);
        ctx.quadraticCurveTo(x, y, x - r, y);
        ctx.quadraticCurveTo(x, y, x, y - r);
        ctx.fill();
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const w = width, h = height, cy = h / 2, e = root.energy;
        const a = Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 1);

        // Dust (every mode except spectrum keeps a little)
        if (root.mode !== "spectrum") {
            for (const d of root.dust) {
                const tw = 0.5 + 0.5 * Math.sin(root.t * 2.2 + d.p * 3);
                ctx.fillStyle = Qt.rgba(0.92, 0.96, 1, Math.min(0.85, (0.12 + 0.4 * tw) * (0.5 + e)));
                ctx.beginPath();
                ctx.arc(d.x * w, d.y * h, d.s * (0.8 + e * 0.8), 0, 6.283);
                ctx.fill();
            }
        }

        if (root.mode === "spectrum") {
            const l = root.levels, n = 24, bw = w / n;
            for (let i = 0; i < n; i++) {
                const src = l && l.length ? l[Math.floor(i / n * l.length)] : 0.08 + 0.06 * Math.sin(root.t * 1.4 + i * 0.7);
                const v = Math.min(1, src * Settings.o.sensitivity / 100);
                const hh = 2 + v * (h * 0.8);
                ctx.fillStyle = i % 6 === 3 ? a : Qt.rgba(0.92, 0.96, 1, 0.55);
                ctx.fillRect(i * bw + bw * 0.35, cy - hh / 2, Math.max(1, bw * 0.3), hh);
            }
            return;
        }

        const stars = [];
        for (const f of root.fx) {
            if (f.k === "star") {
                const life = Math.max(0, f.life);
                const glow = life > 0.75 ? (1 - life) * 4 : life / 0.75;
                ctx.shadowColor = a;
                ctx.shadowBlur = 8;
                ctx.fillStyle = Qt.rgba(1, 1, 1, Math.min(1, glow));
                root.star(ctx, f.x, f.y - (1 - life) * 4, f.r * (0.5 + glow * 0.6));
                stars.push(f);
            } else if (f.k === "ring") {
                ctx.shadowBlur = 0;
                ctx.strokeStyle = Qt.rgba(a.r, a.g, a.b, Math.max(0, f.life) * 0.9);
                ctx.lineWidth = 1;
                ctx.beginPath();
                ctx.arc(f.x, f.y, f.r, 0, 6.283);
                ctx.stroke();
            } else if (f.k === "ray") {
                const g = ctx.createLinearGradient(f.x - f.len, 0, f.x, 0);
                const c = f.warm ? Qt.rgba(1, 0.78, 0.55, 1) : a;
                g.addColorStop(0, Qt.rgba(c.r, c.g, c.b, 0));
                g.addColorStop(1, Qt.rgba(c.r, c.g, c.b, 0.95));
                ctx.shadowColor = c;
                ctx.shadowBlur = 6;
                ctx.strokeStyle = g;
                ctx.lineWidth = 1.2;
                ctx.beginPath();
                ctx.moveTo(f.x - f.len, f.y);
                ctx.lineTo(f.x, f.y);
                ctx.stroke();
            } else if (f.k === "shard") {
                const life = Math.max(0, f.life);
                const grow = Math.min(1, (1 - life) * 5);
                const hh = f.hgt * grow;
                ctx.shadowColor = a;
                ctx.shadowBlur = 6;
                ctx.fillStyle = Qt.rgba(a.r, a.g, a.b, life * 0.75);
                ctx.beginPath();
                ctx.moveTo(f.x, f.y - hh / 2);
                ctx.lineTo(f.x + f.wid / 2, f.y);
                ctx.lineTo(f.x, f.y + hh / 2);
                ctx.lineTo(f.x - f.wid / 2, f.y);
                ctx.closePath();
                ctx.fill();
            }
        }
        ctx.shadowBlur = 0;

        if (root.mode === "constellation" && stars.length > 1) {
            ctx.lineWidth = 0.8;
            for (let i = 1; i < stars.length; i++) {
                const p = stars[i - 1], q = stars[i];
                if (Math.abs(p.x - q.x) > 110)
                    continue;
                ctx.strokeStyle = Qt.rgba(a.r, a.g, a.b, Math.min(p.life, q.life) * 0.6);
                ctx.beginPath();
                ctx.moveTo(p.x, p.y);
                ctx.lineTo(q.x, q.y);
                ctx.stroke();
            }
        }
    }
}

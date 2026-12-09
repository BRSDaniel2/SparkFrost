pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../services/SunetBands.js" as Bands

// The Redare page's progress line, ported from sunet-waveform-reference.html.
// A row of glyphs in the manner of a Tacet mark: smooth needles stacked
// across the line, a main one the bass drives, inner pairs the mids, two
// hairs the treble and one along the line the loudness. The playhead is
// light only. As it passes a glyph, the glyph keeps the sound of that
// moment, so the played part shows the song's history; near the playhead
// the glyphs grow and follow the live sound. A click or a drag moves the
// playhead on a critically damped spring; the player seeks on release.
//
// Four layers: the glyphs' bodies on a Canvas with the reference's own
// Bézier calls; their glow and the played line under them, and the
// playhead's light over them, in shaders (Qt 6's Canvas paints on the CPU
// only, so its blur would cost every frame); the unplayed line and the dots
// between glyphs are plain items. Sizes are the reference's (a 760 px wide
// canvas) times k.
Item {
    id: root

    property real waveHeight: 44
    // How far above its slot the light may reach: the gap above it.
    property real bleed: 14

    implicitHeight: root.waveHeight + 18
    activeFocusOnTab: Media.canSeek
    Accessible.role: Accessible.Slider
    Accessible.name: I18n.t("position")
    Keys.onLeftPressed: root.jump(-5)
    Keys.onRightPressed: root.jump(5)

    readonly property real k: root.width / 760
    readonly property real pad: 24 * root.k
    readonly property real span: Math.max(1, root.width - 2 * root.pad)
    readonly property real cy: root.waveHeight / 2
    // The reference's canvas reaches 65 px above and below its line.
    readonly property real reachUp: Math.min(65 * root.k, root.cy + root.bleed)
    readonly property real reachDown: 65 * root.k

    readonly property bool alive: root.visible && ShellState.panelOpen && root.width > 0
    readonly property bool still: Theme.k <= 0
    readonly property bool debug: SunetCava.debug

    // The playhead, px from the left of the stage; bound by the plain items.
    property real headX: root.pad
    // The time shown on the left, whole seconds.
    property int shownSec: 0

    // ── The reference's glyphs: 18, sized by this pattern, seeded.
    readonly property var pat: [0.2, 0.38, 0.62, 0.4, 0.28, 0.75, 0.45, 0.3, 0.55, 0.35, 0.22, 0.48, 0.3, 0.6, 0.36, 0.24, 0.42, 0.2]
    readonly property int seedBase: 11

    function rng(s) {
        return function () {
            s = (s * 16807) % 2147483647;
            return s / 2147483647;
        };
    }
    function glyph(seed) {
        const r = root.rng(seed * 9973 + root.seedBase), st = [];
        st.push({
            kind: "main",
            v: 0,
            L: 0.85 + r() * 0.3,
            R: 0.85 + r() * 0.3,
            t: 0.12,
            ph: r() * 6
        });
        const n = 2 + Math.floor(r() * 2);
        for (let k = 1; k <= n; k++)
            for (const sg of [-1, 1]) {
                const f = Math.pow(0.52, k) * (0.7 + r() * 0.6);
                st.push({
                    kind: "inner",
                    v: sg * (k * 0.105 + r() * 0.03),
                    L: f * (0.5 + r() * 0.9),
                    R: f * (0.5 + r() * 0.9),
                    t: 0.075 * Math.pow(0.78, k),
                    ph: r() * 6
                });
            }
        for (let h = 0; h < 2; h++) {
            const sg = r() < 0.5 ? -1 : 1, side = r() < 0.5;
            st.push({
                kind: "hair",
                v: sg * (0.03 + r() * 0.1),
                L: side ? 0.55 + r() * 0.5 : 0.1,
                R: side ? 0.1 : 0.55 + r() * 0.5,
                t: 0.018,
                ph: r() * 6
            });
        }
        st.push({
            kind: "axial",
            L: 0.32 + r() * 0.1,
            R: 0.28 + r() * 0.1,
            t: 0.05,
            ph: 0
        });
        return st;
    }

    // Fill colours, dim slate to cream, and the white-hot core's, as the
    // reference writes them, made once.
    readonly property var fills: {
        const out = [];
        for (let i = 0; i <= 255; i++) {
            const k = i / 255;
            out.push("rgb(" + Math.round(70 + 185 * k) + "," + Math.round(82 + 162 * k) + "," + Math.round(98 + 116 * k) + ")");
        }
        return out;
    }
    readonly property var cores: {
        const out = [];
        for (let i = 0; i <= 255; i++)
            out.push("rgba(255,255,250," + (i / 255 * 0.9) + ")");
        return out;
    }

    // Everything that changes from frame to frame, as plain JS, so a frame
    // makes no bindings run and allocates next to nothing.
    property var st: null

    function makeState() {
        const g = [], gs = [], blend = [];
        for (let i = 0; i < root.pat.length; i++) {
            g.push(root.glyph(i + 1));
            gs.push({
                px: 0,
                S: 1,
                b: 0,
                time: 0,
                wob: 0,
                amps: null
            });
            blend.push({
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            });
        }
        // Born at, on the clock; the shader moves and fades them.
        const rings = new Array(8).fill(-10), motes = new Array(64).fill(-10);
        return {
            G: g,
            gs: gs,
            blend: blend,
            B: new Array(root.pat.length).fill(0),
            snap: new Array(root.pat.length).fill(null),
            S: Bands.state(),
            beatFlash: 0,
            act: 0,
            tt: 0,
            clock: 0,
            lastPaint: 0,
            target: 0,
            shown: 0,
            vel: 0,
            dragging: false,
            wanted: -1,
            holdUntil: 0,
            rings: rings,
            motes: motes,
            // the live spectrum as needle sizes, and the template's
            live: {
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            },
            one: {
                main: 1,
                inner: 1,
                hair: 1,
                axial: 1
            },
            // debug: bands at 10 Hz, paint times each 10 s
            nextLog: 0,
            beats: 0,
            statFrom: Date.now(),
            paints: 0,
            paintMs: 0,
            paintMax: 0,
            paintStart: 0,
            rasters: 0,
            rasterMs: 0,
            rasterMax: 0,
            // what the glyphs were last drawn with
            drawn: null,
            ticks: 0,
            tickMs: 0,
            tickMax: 0
        };
    }

    // The position to show: the player's, as Quickshell works it out when
    // read, unless a drag or a seek the player has not caught up with.
    function playerTarget(s) {
        const len = Media.length;
        if (!(len > 0))
            return Media.live ? 1 : 0;
        const p = Math.max(0, Math.min(1, (Media.player?.position ?? 0) / len));
        if (s.wanted >= 0) {
            if (Date.now() < s.holdUntil && Math.abs(p - s.wanted) * len > 1)
                return s.wanted;
            s.wanted = -1;
        }
        return p;
    }

    function setFrom(x) {
        root.st.target = Math.max(0, Math.min(1, (x - root.pad) / root.span));
    }
    function seekTo(p) {
        const s = root.st;
        s.wanted = p;
        s.holdUntil = Date.now() + 1500;
        Media.seek(p);
    }
    function jump(seconds) {
        if (!Media.canSeek || !root.st)
            return;
        const p = Math.max(0, Math.min(1, ((Media.player?.position ?? 0) + seconds) / Media.length));
        root.st.target = p;
        root.ring(true);
        root.seekTo(p);
    }
    // A ring at the playhead: big for a click or a seek, else a beat's.
    function ring(big) {
        if (root.still)
            return;
        const s = root.st, rings = s.rings;
        let i = 0;
        for (let j = 1; j < rings.length; j++)
            if (rings[j] < rings[i])
                i = j;
        rings[i] = s.clock;
        light["r" + i] = Qt.vector4d(s.clock, big ? 1 : 0, 0, 0);
    }
    // A mote shed by the playhead, as the reference makes one.
    function emit(s, head, y) {
        const motes = s.motes;
        let i = 0;
        for (let j = 1; j < motes.length; j++)
            if (motes[j] < motes[i])
                i = j;
        motes[i] = s.clock;
        const k = root.k;
        light["m" + i] = Qt.vector4d(head + (Math.random() - 0.5) * 6 * k, y + (Math.random() - 0.5) * 6 * k, ((Math.random() - 0.7) * 18 - s.vel * 60) * k, (Math.random() - 0.5) * 26 * k);
        light["n" + i] = Qt.vector4d(s.clock, 0.6 + Math.random() * 1.1, Math.random() * 6, 0);
    }

    // Glyphs behind the playhead when the bar appears were played before it
    // listened: they keep the template's shape until it passes them again.
    function seed(s) {
        const head = root.pad + root.span * s.shown;
        const kept = SunetCava.recall(root.trackKey());
        for (let i = 0; i < root.pat.length; i++) {
            const px = root.pad + root.span * (i + 0.5) / root.pat.length;
            s.snap[i] = px < head ? (kept?.[i] ?? {
                    main: 1,
                    inner: 1,
                    hair: 1,
                    axial: 1
                }) : null;
            s.B[i] = px < head ? 0.5 + 0.2 * (1 - (head - px) / root.span) : 0;
        }
    }
    function trackKey() {
        return Media.title + "\u0001" + Media.artist + "\u0001" + Math.round(Media.length);
    }

    // One frame of the reference's frame(), dt seconds after the last.
    function tick(rawDt) {
        const s = root.st;
        if (!s)
            return;
        const t0 = root.debug ? Date.now() : 0;
        const dt = Math.min(0.05, Math.max(0, rawDt));
        const playing = Media.playing;
        const k = root.k;
        s.clock += dt;
        if (playing && !root.still)
            s.tt += dt;
        if (!s.dragging)
            s.target = root.playerTarget(s);

        // A critically damped spring: the playhead glides, never jumps.
        if (root.still) {
            s.shown = s.target;
            s.vel = 0;
        } else {
            const kk = 90, c = 2 * Math.sqrt(kk);
            s.vel += ((s.target - s.shown) * kk - s.vel * c) * dt;
            s.shown += s.vel * dt;
        }
        const speed = Math.abs(s.vel);

        const S = s.S;
        Bands.smooth(S, SunetCava.bands(), playing, dt);
        const beat = playing && Bands.beat(S, dt);
        if (beat && !root.still) {
            root.ring(false);
            s.beatFlash = 1;
            s.beats++;
        }
        s.beatFlash *= Bands.decay(0.88, dt);
        // Sound present: 1 while it plays, fading out with the bands in a
        // pause or a silence, when the idle breath shows.
        const act = playing && S.rms > 0.02 ? 1 : 0;
        s.act += (act - s.act) * Bands.share(act > s.act ? 0.55 : 0.10, dt);

        const W = root.span, y = root.reachUp;
        const head = root.pad + W * s.shown;
        const live = s.live;
        live.main = 0.55 + 0.9 * S.bass;
        live.inner = 0.5 + 1.0 * S.mid;
        live.hair = 0.4 + 1.4 * S.treb;
        live.axial = 0.6 + 0.8 * S.rms;
        const n = root.pat.length, lerp = Bands.share(0.08, dt), sig = 38 * k;
        for (let i = 0; i < n; i++) {
            const px = root.pad + W * (i + 0.5) / n, on = px < head, d = px - head;
            const prox = Math.exp(-d * d / (2 * sig * sig));
            // The sound the moment the playhead passes: the song's history.
            if (on && !s.snap[i])
                s.snap[i] = {
                    main: live.main,
                    inner: live.inner,
                    hair: live.hair,
                    axial: live.axial
                };
            if (!on)
                s.snap[i] = null;
            let amps = on ? s.snap[i] : null;
            if (prox > 0.05) {
                const base = amps || s.one;
                const b = s.blend[i];
                b.main = base.main + (live.main - base.main) * prox;
                b.inner = base.inner + (live.inner - base.inner) * prox;
                b.hair = base.hair + (live.hair - base.hair) * prox;
                b.axial = base.axial + (live.axial - base.axial) * prox;
                amps = b;
            }
            const goal = (on ? 0.5 + 0.2 * (1 - (head - px) / W) : 0) + prox * (0.45 + 0.5 * S.rms + 0.3 * s.beatFlash);
            s.B[i] = root.still ? goal : s.B[i] + (goal - s.B[i]) * lerp;
            const g = s.gs[i];
            g.px = px;
            g.S = ((on ? 24 : 15) * root.pat[i] + 5 + prox * 10 * S.rms) * k;
            g.b = s.B[i];
            g.time = s.tt + i;
            g.wob = (on ? 0.4 : 0) + prox * 1.2;
            g.amps = amps;
        }

        // The playhead's strength. The reference's floor of 0.55 hid its idle
        // breath; here the floor follows the sound, so a pause or a silence
        // breathes at about 0.25 and playing music looks as it does there.
        const idle = 0.25 + 0.08 * Math.sin(Date.now() / 600);
        const br = Math.max(idle, 0.55 * s.act + 0.6 * S.rms + 0.35 * s.beatFlash + Math.min(0.5, speed * 3));

        // Motes.
        if (!root.still) {
            // The reference's chance per 60 Hz frame (at most one), as a rate.
            let n = Math.min(1, playing ? 0.1 + S.treb * 0.6 + S.rms * 0.2 + speed * 4 : 0.03) * 60 * dt;
            for (; n >= 1; n--)
                root.emit(s, head, y);
            if (Math.random() < n)
                root.emit(s, head, y);
        }

        root.headX = head;
        const sec = Math.max(0, Math.floor(s.shown * Media.length));
        if (sec !== root.shownSec)
            root.shownSec = sec;
        root.send(s, head, br, S);
        // The glyphs at up to about 120 frames a second, every frame while
        // the playhead glides; not at all once a pause has settled.
        const fast = s.dragging || speed > 0.02;
        if ((fast || (s.clock - s.lastPaint) >= 0.006) && root.changed(s)) {
            s.lastPaint = s.clock;
            glyphs.requestPaint();
        }

        if (root.debug)
            root.report(s, t0, beat);
    }

    // Whether the glyphs would be drawn differently from the last time:
    // not once a pause has settled.
    function changed(s) {
        const S = s.S, n = s.B.length;
        let d = s.drawn;
        if (!d) {
            d = s.drawn = {
                B: new Array(n).fill(-1),
                w: -1,
                tt: -1,
                shown: -1,
                bass: -1,
                mid: -1,
                treb: -1,
                rms: -1
            };
        }
        let moved = root.width !== d.w || s.tt !== d.tt || Math.abs(s.shown - d.shown) > 1e-6 || Math.abs(S.bass - d.bass) > 5e-4 || Math.abs(S.mid - d.mid) > 5e-4 || Math.abs(S.treb - d.treb) > 5e-4 || Math.abs(S.rms - d.rms) > 5e-4;
        for (let i = 0; i < n && !moved; i++)
            moved = Math.abs(s.B[i] - d.B[i]) > 5e-4;
        if (!moved)
            return false;
        for (let i = 0; i < n; i++)
            d.B[i] = s.B[i];
        d.w = root.width;
        d.tt = s.tt;
        d.shown = s.shown;
        d.bass = S.bass;
        d.mid = S.mid;
        d.treb = S.treb;
        d.rms = S.rms;
        return true;
    }

    // The frame's numbers to the shaders.
    function send(s, head, br, S) {
        const B = s.B;
        glow.b0 = Qt.vector4d(B[0], B[1], B[2], B[3]);
        glow.b1 = Qt.vector4d(B[4], B[5], B[6], B[7]);
        glow.b2 = Qt.vector4d(B[8], B[9], B[10], B[11]);
        glow.b3 = Qt.vector4d(B[12], B[13], B[14], B[15]);
        glow.b4 = Qt.vector4d(B[16], B[17], 0, 0);
        under.head = head;
        light.head = head;
        light.br = br;
        light.bass = S.bass;
        light.mid = S.mid;
        light.treb = S.treb;
        light.rms = S.rms;
        light.flash = s.beatFlash;
        light.now = s.clock;
        light.tt = s.tt;
    }

    // The glyphs' bodies, as drawG() fills them (its glow is in the shaders).
    function paint(x) {
        const s = root.st;
        x.setTransform(1, 0, 0, 1, 0, 0);
        x.clearRect(0, 0, glyphs.width, glyphs.height);
        if (!s)
            return;
        const t0 = root.debug ? Date.now() : 0;
        s.paintStart = t0;
        const y = root.reachUp;
        for (let i = 0; i < s.G.length; i++) {
            const g = s.G[i], d = s.gs[i], amps = d.amps, S = d.S;
            x.setTransform(0, S, -S, 0, d.px, y);
            x.beginPath();
            for (const n of g) {
                const a = amps ? amps[n.kind] : 1;
                const m = a * (1 + d.wob * 0.12 * Math.sin(d.time * 2.2 + n.ph));
                const L = n.L * m, R = n.R * m;
                if (n.kind === "axial") {
                    x.moveTo(0, -L);
                    x.bezierCurveTo(-n.t, -L * 0.3, -n.t, R * 0.3, 0, R);
                    x.bezierCurveTo(n.t, R * 0.3, n.t, -L * 0.3, 0, -L);
                } else {
                    x.moveTo(-L, n.v);
                    x.bezierCurveTo(-L * 0.28, n.v - n.t, R * 0.28, n.v - n.t, R, n.v);
                    x.bezierCurveTo(R * 0.28, n.v + n.t, -L * 0.28, n.v + n.t, -L, n.v);
                }
            }
            const kb = Math.min(1, d.b);
            x.fillStyle = root.fills[Math.round(kb * 255)];
            x.fill();
            // The white-hot core along the main needle.
            if (d.b > 0.35) {
                const mn = g[0], a = amps ? amps.main : 1, L = mn.L * a, R = mn.R * a;
                x.beginPath();
                x.moveTo(-L * 0.8, 0);
                x.bezierCurveTo(-L * 0.2, -mn.t * 0.35, R * 0.2, -mn.t * 0.35, R * 0.8, 0);
                x.bezierCurveTo(R * 0.2, mn.t * 0.35, -L * 0.2, mn.t * 0.35, -L * 0.8, 0);
                x.fillStyle = root.cores[Math.round(kb * 255)];
                x.fill();
            }
        }
        x.setTransform(1, 0, 0, 1, 0, 0);
        if (root.debug) {
            const ms = Date.now() - t0;
            s.paints++;
            s.paintMs += ms;
            s.paintMax = Math.max(s.paintMax, ms);
        }
    }

    // SPARKFROST_DEBUG_SUNET=1: the bands ten times a second, and the time a
    // frame takes every ten seconds (Date.now() counts whole ms, so the
    // averages hold over many frames; the maxima are rounded up).
    function report(s, t0, beat) {
        const now = Date.now();
        const ms = now - t0;
        s.ticks++;
        s.tickMs += ms;
        s.tickMax = Math.max(s.tickMax, ms);
        if (now >= s.nextLog) {
            s.nextLog = now + 100;
            const S = s.S;
            console.log("sunet bass=" + S.bass.toFixed(2) + " mid=" + S.mid.toFixed(2) + " treb=" + S.treb.toFixed(2) + " rms=" + S.rms.toFixed(2) + " beats=" + s.beats + (beat ? " BEAT" : "") + " src=" + (SunetCava.running ? SunetCava.listening : "none"));
        }
        if (now - s.statFrom >= 10000) {
            console.log("sunet frames: " + s.ticks + " in " + ((now - s.statFrom) / 1000).toFixed(1) + " s; tick avg " + (s.tickMs / Math.max(1, s.ticks)).toFixed(2) + " ms max " + s.tickMax + " ms; onPaint avg " + (s.paintMs / Math.max(1, s.paints)).toFixed(2) + " ms max " + s.paintMax + " ms; paint with raster avg " + (s.rasterMs / Math.max(1, s.rasters)).toFixed(2) + " ms max " + s.rasterMax + " ms over " + s.rasters + " paints");
            s.statFrom = now;
            s.ticks = s.tickMs = s.tickMax = 0;
            s.paints = s.paintMs = s.paintMax = 0;
            s.rasters = s.rasterMs = s.rasterMax = 0;
        }
    }

    Component.onCompleted: {
        Cava.watch(true);
        SunetCava.use(true);
        const s = root.makeState();
        s.target = s.shown = root.playerTarget(s);
        root.st = s;
        for (let i = 0; i < 8; i++)
            light["r" + i] = Qt.vector4d(-10, 0, 0, 0);
        for (let i = 0; i < 64; i++)
            light["n" + i] = Qt.vector4d(-10, 0, 0, 0);
        root.seed(s);
        root.tick(0);
    }
    Component.onDestruction: {
        if (root.st)
            SunetCava.keep(root.trackKey(), root.st.snap);
        Cava.watch(false);
        SunetCava.use(false);
    }

    Connections {
        target: Media
        // A new song: its history starts empty.
        function onTrackSerialChanged() {
            const s = root.st;
            if (!s)
                return;
            for (let i = 0; i < s.snap.length; i++)
                s.snap[i] = null;
        }
    }

    FrameAnimation {
        running: root.alive && !root.still
        onTriggered: root.tick(frameTime)
    }
    // Without motion: the state of the moment, four times a second.
    Timer {
        interval: 250
        repeat: true
        running: root.alive && root.still
        onTriggered: root.tick(0.25)
    }

    // ── Drawing, over the slot and a little beyond it, as the reference's
    // canvas reaches beyond its line.
    Item {
        id: stage
        y: root.cy - root.reachUp
        width: root.width
        height: root.reachUp + root.reachDown

        // The unplayed line.
        Rectangle {
            x: root.headX
            y: root.reachUp - height / 2
            width: Math.max(0, root.pad + root.span - root.headX)
            height: Math.max(1, root.k)
            antialiasing: true
            color: Qt.rgba(110 / 255, 125 / 255, 140 / 255, 0.4)
        }
        // A tiny diamond between each two glyphs.
        Repeater {
            model: root.pat.length - 1

            delegate: Rectangle {
                id: dot
                required property int index
                readonly property real at: root.pad + root.span * (dot.index + 1) / root.pat.length
                x: dot.at - width / 2
                y: root.reachUp - height / 2
                width: 2.4 * root.k
                height: width
                rotation: 45
                antialiasing: true
                color: dot.at < root.headX ? Qt.rgba(1, 236 / 255, 200 / 255, 0.75) : Qt.rgba(110 / 255, 125 / 255, 140 / 255, 0.55)
            }
        }

        // The glow's first pass, drawn only into its texture.
        ShaderEffect {
            id: glow
            width: stage.width
            height: stage.height
            property var src: glyphs
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real pad: root.pad
            readonly property real span: root.span
            readonly property real k: root.k
            property vector4d b0
            property vector4d b1
            property vector4d b2
            property vector4d b3
            property vector4d b4
            fragmentShader: Qt.resolvedUrl("../shaders/tacet_glow.frag.qsb")
        }
        ShaderEffectSource {
            id: glowPass
            visible: false
            sourceItem: glow
            hideSource: true
            format: ShaderEffectSource.RGBA16F
        }

        // The glow and the played line, under the glyphs.
        ShaderEffect {
            id: under
            width: stage.width
            height: stage.height
            property var glow: glowPass
            property var src: glyphs
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real pad: root.pad
            readonly property real span: root.span
            readonly property real k: root.k
            property real head: root.pad
            readonly property real cy: root.reachUp
            readonly property real line: Math.max(1, 1.8 * root.k)
            readonly property vector4d b0: glow.b0
            readonly property vector4d b1: glow.b1
            readonly property vector4d b2: glow.b2
            readonly property vector4d b3: glow.b3
            readonly property vector4d b4: glow.b4
            fragmentShader: Qt.resolvedUrl("../shaders/tacet_under.frag.qsb")
        }

        // The glyphs' bodies.
        Canvas {
            id: glyphs
            width: stage.width
            height: stage.height
            renderTarget: Canvas.Image
            renderStrategy: Canvas.Immediate
            onPaint: root.paint(getContext("2d"))
            // With the Immediate strategy the glyphs are rasterized before
            // this, on the same thread: the time since onPaint began is the
            // whole cost of a paint.
            onPainted: {
                const s = root.st;
                if (!root.debug || !s || s.paintStart === 0)
                    return;
                const ms = Date.now() - s.paintStart;
                s.rasters++;
                s.rasterMs += ms;
                s.rasterMax = Math.max(s.rasterMax, ms);
                s.paintStart = 0;
            }
        }

        // The playhead: light only.
        ShaderEffect {
            id: light
            width: stage.width
            height: stage.height
            readonly property vector2d size: Qt.vector2d(width, height)
            readonly property real k: root.k
            property real head: root.pad
            readonly property real cy: root.reachUp
            property real br: 0
            property real bass: 0
            property real mid: 0
            property real treb: 0
            property real rms: 0
            property real flash: 0
            property real now: 0
            property real tt: 0
            property vector4d r0
            property vector4d r1
            property vector4d r2
            property vector4d r3
            property vector4d r4
            property vector4d r5
            property vector4d r6
            property vector4d r7
            property vector4d m0
            property vector4d m1
            property vector4d m2
            property vector4d m3
            property vector4d m4
            property vector4d m5
            property vector4d m6
            property vector4d m7
            property vector4d m8
            property vector4d m9
            property vector4d m10
            property vector4d m11
            property vector4d m12
            property vector4d m13
            property vector4d m14
            property vector4d m15
            property vector4d m16
            property vector4d m17
            property vector4d m18
            property vector4d m19
            property vector4d m20
            property vector4d m21
            property vector4d m22
            property vector4d m23
            property vector4d m24
            property vector4d m25
            property vector4d m26
            property vector4d m27
            property vector4d m28
            property vector4d m29
            property vector4d m30
            property vector4d m31
            property vector4d m32
            property vector4d m33
            property vector4d m34
            property vector4d m35
            property vector4d m36
            property vector4d m37
            property vector4d m38
            property vector4d m39
            property vector4d m40
            property vector4d m41
            property vector4d m42
            property vector4d m43
            property vector4d m44
            property vector4d m45
            property vector4d m46
            property vector4d m47
            property vector4d m48
            property vector4d m49
            property vector4d m50
            property vector4d m51
            property vector4d m52
            property vector4d m53
            property vector4d m54
            property vector4d m55
            property vector4d m56
            property vector4d m57
            property vector4d m58
            property vector4d m59
            property vector4d m60
            property vector4d m61
            property vector4d m62
            property vector4d m63
            property vector4d n0
            property vector4d n1
            property vector4d n2
            property vector4d n3
            property vector4d n4
            property vector4d n5
            property vector4d n6
            property vector4d n7
            property vector4d n8
            property vector4d n9
            property vector4d n10
            property vector4d n11
            property vector4d n12
            property vector4d n13
            property vector4d n14
            property vector4d n15
            property vector4d n16
            property vector4d n17
            property vector4d n18
            property vector4d n19
            property vector4d n20
            property vector4d n21
            property vector4d n22
            property vector4d n23
            property vector4d n24
            property vector4d n25
            property vector4d n26
            property vector4d n27
            property vector4d n28
            property vector4d n29
            property vector4d n30
            property vector4d n31
            property vector4d n32
            property vector4d n33
            property vector4d n34
            property vector4d n35
            property vector4d n36
            property vector4d n37
            property vector4d n38
            property vector4d n39
            property vector4d n40
            property vector4d n41
            property vector4d n42
            property vector4d n43
            property vector4d n44
            property vector4d n45
            property vector4d n46
            property vector4d n47
            property vector4d n48
            property vector4d n49
            property vector4d n50
            property vector4d n51
            property vector4d n52
            property vector4d n53
            property vector4d n54
            property vector4d n55
            property vector4d n56
            property vector4d n57
            property vector4d n58
            property vector4d n59
            property vector4d n60
            property vector4d n61
            property vector4d n62
            property vector4d n63
            fragmentShader: Qt.resolvedUrl("../shaders/tacet_light.frag.qsb")
        }
    }

    // ── As the old line had them: the pointer's place and time, the focus
    // frame, the times.
    Rectangle {
        x: Math.round(Math.max(0, Math.min(root.width - 1, mouse.mouseX)))
        y: 3
        width: 1
        height: root.waveHeight - 6
        color: Theme.alpha(Theme.khaki, 0.75)
        opacity: mouse.containsMouse && Media.canSeek ? 1 : 0

        Behavior on opacity {
            OpacityAnimator {
                duration: Theme.t100
            }
        }
    }

    Rectangle {
        visible: root.activeFocus
        width: root.width + 6
        height: root.waveHeight + 6
        x: -3
        y: -3
        color: "transparent"
        border.width: 1
        border.color: Theme.khaki
    }

    Tag {
        x: Math.max(-4, Math.min(root.width - width + 4, mouse.mouseX - width / 2))
        y: -height - 1
        z: 2
        text: Media.time(Math.max(0, Math.min(1, (mouse.mouseX - root.pad) / root.span)) * Media.length)
        shown: mouse.containsMouse && Media.canSeek
    }

    MouseArea {
        id: mouse
        width: root.width
        height: root.waveHeight
        hoverEnabled: true
        preventStealing: true
        cursorShape: Media.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: m => {
            if (!Media.canSeek || !root.st)
                return;
            root.st.dragging = true;
            root.setFrom(m.x);
            root.ring(true);
        }
        onPositionChanged: m => {
            if (root.st?.dragging)
                root.setFrom(m.x);
        }
        onReleased: {
            if (!root.st?.dragging)
                return;
            root.st.dragging = false;
            root.seekTo(root.st.target);
        }
        onCanceled: {
            if (root.st)
                root.st.dragging = false;
        }
    }

    Item {
        y: root.waveHeight + 2
        width: root.width
        height: 16

        Txt {
            visible: !Media.live
            anchors.left: parent.left
            text: Media.time(root.shownSec)
            mono: true
            font.pixelSize: 10
            color: Theme.text3
        }
        Txt {
            visible: !Media.live
            anchors.right: parent.right
            text: Media.length > 0 ? Media.time(Media.length) : "—"
            mono: true
            font.pixelSize: 10
            color: Theme.text3
        }
        // A broadcast has no length: say so instead of 0:00.
        Row {
            visible: Media.live
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.badge

                SequentialAnimation on opacity {
                    running: Media.live && ShellState.panelOpen && Theme.k > 0
                    loops: Animation.Infinite
                    alwaysRunToEnd: true

                    NumberAnimation {
                        to: 0.35
                        duration: Math.round(700 * Theme.k)
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        to: 1
                        duration: Math.round(700 * Theme.k)
                        easing.type: Easing.InOutSine
                    }
                }
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: "LIVE"
                mono: true
                font.pixelSize: 10
                weight: Font.DemiBold
                color: Theme.badge
            }
        }
    }
}

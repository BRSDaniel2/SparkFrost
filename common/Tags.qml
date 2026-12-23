pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// The title tags of the tag workshop (Settings → Identity → Tags).
//
// A tag is a plain object kept in Settings.o.tags:
//   id        unique
//   text      what it says; "" is the profile's title (Profile.titleTag)
//   icon      "star" | "emoji" | "image" | "none", with `emoji` or `image`
//   shape     "capsule" | "ribbon" | "diamond" | "shard" | "cut" |
//             "slant" | "ticket" | "crest"
//   tone      one of `tones`, "custom" (deep → light) or "wallpaper"
//   outline, glow   0..100
//   size      percent;  caps  capitals;  ink  the words' colour, "" white
//   fx        per effect: { on, speed (percent), amount (percent), color }
//             where color "" is the tag's own
// Settings.o.tagCurrent names the one in use; "" keeps the plain capsule
// in Settings.o.tagTone, as before the workshop.
Singleton {
    id: root

    // [light, deep] per tone, as the game's title tags.
    readonly property var tones: ({
            ice: ["#5BE2FA", "#1E6F93"],
            amethyst: ["#C356FC", "#4E2378"],
            gold: ["#F7E3A3", "#8A6A2A"],
            ember: ["#FF9A6B", "#8C2F1F"],
            storm: ["#B79CFF", "#3D2A8C"],
            jade: ["#7BE0B5", "#1F6B53"],
            sun: ["#E2342A", "#3A0A07"],
            bone: ["#CDC4BA", "#3A3631"]
        })
    readonly property var toneNames: ["ice", "amethyst", "gold", "ember", "storm", "jade", "sun", "bone"]
    readonly property var shapes: ["capsule", "ribbon", "diamond", "shard", "cut", "slant", "ticket", "crest"]
    // Drawn by the tag's shader, then by the text.
    readonly property var effects: ["frost", "sweep", "sparks", "pulse", "flow", "aurora", "flame", "orbit", "wave", "glitch"]

    function fx(on, speed, amount) {
        return {
            on: on,
            speed: speed ?? 100,
            amount: amount ?? 70,
            color: ""
        };
    }
    function blankFx() {
        const out = {};
        for (const e of root.effects)
            out[e] = root.fx(false);
        return out;
    }

    // A whole tag: the defaults, then `over` (fx merged effect by effect).
    function make(over) {
        const o = over ?? {};
        const base = {
            id: "",
            text: "",
            icon: "star",
            emoji: "",
            image: "",
            shape: "capsule",
            tone: "ice",
            deep: "#1E6F93",
            light: "#5BE2FA",
            outline: 45,
            glow: 0,
            size: 100,
            caps: false,
            ink: "",
            fx: root.blankFx()
        };
        const out = Object.assign({}, base, o);
        const fxs = root.blankFx();
        for (const e of root.effects) {
            const given = (o.fx ?? {})[e];
            if (given)
                fxs[e] = Object.assign({}, fxs[e], given);
        }
        out.fx = fxs;
        return out;
    }

    // Starting points in the workshop.
    readonly property var templates: [root.make({
            id: "tpl-frost",
            tone: "ice",
            shape: "cut",
            outline: 60,
            glow: 55,
            fx: {
                frost: root.fx(true, 100, 80),
                sweep: root.fx(true, 100, 70),
                sparks: root.fx(true, 90, 55)
            }
        }), root.make({
            id: "tpl-gold",
            tone: "gold",
            shape: "ribbon",
            outline: 55,
            glow: 45,
            fx: {
                sweep: root.fx(true, 120, 85),
                pulse: root.fx(true, 70, 45)
            }
        }), root.make({
            id: "tpl-aurora",
            tone: "storm",
            shape: "capsule",
            outline: 40,
            glow: 50,
            fx: {
                aurora: root.fx(true, 80, 75),
                flow: root.fx(true, 70, 50),
                sparks: root.fx(true, 70, 40)
            }
        }), root.make({
            id: "tpl-ember",
            tone: "ember",
            shape: "diamond",
            outline: 50,
            glow: 60,
            fx: {
                pulse: root.fx(true, 110, 70),
                sparks: root.fx(true, 130, 60),
                wave: root.fx(true, 80, 45)
            }
        }), root.make({
            id: "tpl-glitch",
            tone: "amethyst",
            shape: "shard",
            outline: 70,
            glow: 40,
            fx: {
                glitch: root.fx(true, 100, 70),
                flow: root.fx(true, 140, 60),
                sweep: root.fx(true, 160, 50)
            }
        }), root.make({
            id: "tpl-flame",
            tone: "ember",
            shape: "slant",
            outline: 60,
            glow: 50,
            fx: {
                flame: root.fx(true, 100, 80),
                flow: root.fx(true, 90, 50)
            }
        }), root.make({
            id: "tpl-orbit",
            tone: "jade",
            shape: "ticket",
            outline: 50,
            glow: 35,
            fx: {
                orbit: root.fx(true, 100, 85),
                sweep: root.fx(true, 70, 45)
            }
        }), root.make({
            id: "tpl-sun",
            tone: "sun",
            shape: "cut",
            outline: 70,
            glow: 30,
            caps: true,
            fx: {
                sweep: root.fx(true, 80, 60),
                pulse: root.fx(true, 60, 35)
            }
        })]

    readonly property var saved: Settings.o.tags ?? []
    readonly property var current: {
        const id = Settings.o.tagCurrent;
        const found = id !== "" ? root.saved.find(t => t.id === id) : undefined;
        if (found)
            return root.make(found);
        return root.make({
            tone: Settings.o.tagTone
        });
    }
    // Shown after it, in the order they were picked.
    readonly property var extras: (Settings.o.tagExtra ?? []).filter(id => id !== Settings.o.tagCurrent).map(id => root.saved.find(t => t.id === id)).filter(t => t).map(t => root.make(t))
    function toggleExtra(id) {
        const list = Array.from(Settings.o.tagExtra ?? []);
        Settings.o.tagExtra = list.includes(id) ? list.filter(x => x !== id) : list.concat([id]).slice(-4);
    }
    // The ribbon's design; null is the bronze ribbon.
    readonly property var ribbon: {
        const found = Settings.o.ribbonTag !== "" ? root.saved.find(t => t.id === Settings.o.ribbonTag) : undefined;
        return found ? root.make(found) : null;
    }
    readonly property bool custom: root.saved.some(t => t.id === Settings.o.tagCurrent)

    // [deep, light] for a tag.
    function colorsOf(t) {
        if (t.tone === "custom")
            return [t.deep || "#1E6F93", t.light || "#5BE2FA"];
        if (t.tone === "wallpaper") {
            const l = WallAccent.color;
            return [Qt.darker(l, 2.6), Qt.lighter(l, 1.05)];
        }
        const p = root.tones[t.tone] ?? root.tones.ice;
        return [p[1], p[0]];
    }
    function anyMotion(t) {
        for (const e of root.effects)
            if (t.fx?.[e]?.on && (t.fx[e].amount ?? 0) > 0)
                return true;
        return false;
    }

    function newId() {
        return "t" + Date.now().toString(36) + Math.floor(Math.random() * 1296).toString(36);
    }
    function store(list) {
        Settings.o.tags = list;
    }

    // Change the tag in use. A plain capsule becomes a saved tag first.
    function edit(changes) {
        const cur = root.current;
        const next = root.make(Object.assign({}, cur, changes));
        if (!root.custom) {
            next.id = root.newId();
            root.store(root.saved.concat([next]));
            Settings.o.tagCurrent = next.id;
            return;
        }
        root.store(root.saved.map(t => t.id === next.id ? next : t));
    }
    function editFx(effect, changes) {
        const fxs = Object.assign({}, root.current.fx);
        fxs[effect] = Object.assign({}, fxs[effect], changes);
        root.edit({
            fx: fxs
        });
    }
    // A new saved tag from a template (or a copy of the one in use).
    function addFrom(t) {
        const next = root.make(Object.assign({}, t, {
            id: root.newId(),
            text: t.text ?? ""
        }));
        root.store(root.saved.concat([next]));
        Settings.o.tagCurrent = next.id;
    }
    function select(id) {
        Settings.o.tagCurrent = id;
    }
    function remove(id) {
        root.store(root.saved.filter(t => t.id !== id));
        if ((Settings.o.tagExtra ?? []).includes(id))
            Settings.o.tagExtra = Settings.o.tagExtra.filter(x => x !== id);
        if (Settings.o.ribbonTag === id)
            Settings.o.ribbonTag = "";
        if (Settings.o.tagCurrent === id)
            Settings.o.tagCurrent = "";
    }
}

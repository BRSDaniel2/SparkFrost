pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "Palette.js" as Palette

// Design tokens. Every size, color and duration in the shell comes from here,
// so the whole look can be tuned in one place (and from the settings window).
Singleton {
    id: root

    // ── The wallpaper's colours. With the accent "from wallpaper" every role
    // below leans towards the wallpaper's own palette (WallAccent.roles, the
    // Material roles Ryoku or matugen give), by paletteFollow: 0 keeps the
    // game's ink, 100 takes the wallpaper's. Surfaces, text, icons, labels,
    // rims and lines follow, not only the accent.
    readonly property real follow: root.colours === "wallpaper" ? Math.max(0, Math.min(1, (Settings.o.paletteFollow ?? 70) / 100)) : 0
    // The Ryoku edition's ink (Editions.qml): bone on black, as on ryoku.dev.
    readonly property bool ryoku: Settings.o.edition === "ryoku"
    // ── Where the colours come from (Settings → Appearance → Colour):
    // "theme" the edition's own with one accent, "mine" the three picked for
    // this edition, "wallpaper" the wallpaper's. Older settings said it with
    // the accent.
    readonly property string colourMode: Settings.o.colorMode !== "theme" ? Settings.o.colorMode : Settings.o.accent === "wallpaper" ? "wallpaper" : "theme"
    readonly property string colours: root.colourMode === "wallpaper" && !WallAccent.ready && !WallAccent.picks?.main ? "theme" : root.colourMode
    // What an edition is painted in when nothing is changed.
    readonly property var usual: ({
            sparkfrost: {
                main: Qt.darker("#9be7eb", 1),
                metal: Qt.darker("#d7c396", 1),
                plate: Qt.darker("#182028", 1)
            },
            ryoku: {
                main: Qt.darker("#e2342a", 1),
                metal: Qt.darker("#bdb09d", 1),
                plate: Qt.darker("#12110f", 1)
            }
        })
    function hex(text, other) {
        return /^#[0-9a-fA-F]{6}$/.test(String(text ?? "")) ? Qt.darker(text, 1) : other;
    }
    // The main colours of an edition in a mode. `raw` and `shift` are for the
    // effects with hues of their own (shaders/shift.glsl): they are given the
    // accent they were painted for, and turned as a whole.
    function dress(edition, mode) {
        const rk = edition === "ryoku", u = root.usual[rk ? "ryoku" : "sparkfrost"], o = Settings.o;
        let main = u.main, metal = u.metal, plate = u.plate;
        if (mode === "mine") {
            main = root.hex(rk ? o.myRyoku : o.myIce, main);
            metal = root.hex(rk ? o.myRyokuMetal : o.myIceMetal, metal);
            plate = root.hex(rk ? o.myRyokuPlate : o.myIcePlate, plate);
        } else if (mode === "wallpaper") {
            // By itself, but for what was taken from the picture by hand.
            const r = WallAccent.roles, by = WallAccent.picks ?? {};
            main = root.hex(by.main, WallAccent.ready ? Palette.vivid(Qt.darker(WallAccent.color, 1), u.main) : main);
            metal = root.hex(by.metal, root.hex(r?.tertiary, metal));
            plate = root.hex(by.plate, root.hex(r?.surfaceContainer, plate));
        }
        const same = Qt.colorEqual(main, u.main);
        if (!same)
            main = Palette.legible(main, Qt.darker("#12151a", 1), 4);
        return {
            main: main,
            metal: metal,
            plate: plate,
            raw: u.main,
            shift: same ? Qt.vector4d(1, 0, 0, 0) : Palette.turn(u.main, main, rk ? 1 : 0)
        };
    }
    readonly property var worn: root.dress(Settings.o.edition, root.colours)
    readonly property color rawAccent: root.colours === "theme" ? root.accent : root.worn.raw
    readonly property vector4d shift: root.worn.shift

    function tone(ice, role, bone) {
        const base = root.ryoku && bone !== undefined ? bone : ice;
        if (root.colours === "mine" || root.colours === "wallpaper" && WallAccent.picks?.[root.partOf(role)])
            return root.mine(Qt.darker(base, 1), role);
        const hex = String(WallAccent.roles?.[role] ?? "");
        if (root.follow <= 0 || !/^#[0-9a-fA-F]{6}$/.test(hex))
            return base;
        const b = Qt.darker(base, 1.0), w = Qt.darker(hex, 1.0), t = root.follow;
        return Qt.rgba(b.r + (w.r - b.r) * t, b.g + (w.g - b.g) * t, b.b + (w.b - b.b) * t, b.a);
    }

    // A fixed colour of the shell's, as cool or as golden, in the colours worn.
    function asMain(c) {
        return Palette.lean(Qt.darker(c, 1), root.worn.main, root.worn.raw);
    }
    function asMetal(c) {
        return Palette.lean(Qt.darker(c, 1), root.worn.metal, root.usual[root.ryoku ? "ryoku" : "sparkfrost"].metal);
    }
    // Which of the three colours a role goes with; text keeps its own.
    function partOf(role) {
        if (role === "onSurface")
            return "";
        if (/^surface|Container$/.test(role) && !/^on/.test(role))
            return "plate";
        // Quiet text and lines: the ice's are cool, Ryoku's are bone.
        return /^(onSurfaceVariant|outline|outlineVariant)$/.test(role) && !root.ryoku ? "main" : "metal";
    }
    // The same roles from three picked colours.
    function mine(base, role) {
        const u = root.usual[root.ryoku ? "ryoku" : "sparkfrost"], w = root.worn, part = root.partOf(role);
        return part === "" ? base : part === "plate" ? Palette.plate(base, w.plate, u.plate) : Palette.lean(base, w[part], u[part]);
    }

    // ── Ink ramp, measured from Wuthering Waves 3.x menus: cold teal-black
    // plates, ivory text, one muted gold for labels and a paler gold for what
    // is selected. Saturated colour is kept for state and the accent only.
    readonly property color deepest: root.tone("#061114", "surfaceContainerLowest", "#000000")
    readonly property color page: root.tone("#0b151b", "surface", "#050505")
    readonly property color card: root.tone("#101820", "surfaceContainerLow", "#0a0a09")
    readonly property color raised: root.tone("#182028", "surfaceContainer", "#12110f")
    readonly property color strip: root.tone("#182030", "surfaceContainerHigh", "#171513")
    readonly property color lift: root.tone("#202838", "surfaceContainerHighest", "#23201d")
    readonly property color text1: root.tone("#F8F4E7", "onSurface", "#E6DED4")
    readonly property color text2: Settings.o.highContrast ? Qt.tint(root.quiet2, Qt.rgba(1, 1, 1, 0.55)) : root.quiet2
    readonly property color quiet2: root.tone("#B7C6D5", "onSurfaceVariant", "#CDC4BA")
    readonly property color text3: Settings.o.highContrast ? Qt.tint(root.quiet3, Qt.rgba(1, 1, 1, 0.5)) : root.quiet3
    readonly property color quiet3: root.tone("#7E8C99", "outline", "#928A81")
    readonly property color gold: root.tone("#D7C396", "tertiary", "#BDB09D")
    readonly property color select: root.tone("#FFF8CE", "onPrimaryContainer", "#FFF6EA")
    readonly property color khaki: root.tone("#C2C6B2", "secondary", "#CDC4BA")
    readonly property color hoverEdge: root.tone("#9A8C70", "outline", "#8A8178")
    readonly property color warmGold: root.tone("#F7EBA6", "tertiaryFixed", "#E8D9BD")
    readonly property color badge: "#E83848"
    readonly property color hairline: Settings.o.highContrast ? root.hairlineStrong : root.tone("#384653", "outlineVariant", "#38342F")
    readonly property color hairlineStrong: root.tone("#5D6F75", "outline", "#6E675F")
    readonly property color highlight: Qt.rgba(1, 1, 1, 0.06)
    readonly property color hover: Qt.rgba(0.97, 0.96, 0.91, 0.06)
    readonly property color pressed: Qt.rgba(0.97, 0.96, 0.91, 0.10)
    readonly property color well: root.tone(Qt.rgba(0.024, 0.067, 0.078, 0.55), "surfaceContainerLowest")

    // The interface's size (Scaled.qml).
    readonly property real zoom: Math.max(0.7, Math.min(2, (Settings.o.uiScale || 100) / 100))

    // Status colors carry state only, always next to an icon and a word.
    readonly property color warning: "#fbb315"
    readonly property color critical: "#E83848"
    readonly property color good: "#4cc38a"

    // ── Accent: one cool color, used rarely (selection, the wave, one key figure).
    readonly property var accents: ({
            "ice": "#9BE7EB",
            "aurora": "#6fcfa8",
            "amethyst": "#a99beb",
            "ember": "#e8955a",
            "sun": "#e2342a"
        })
    readonly property color accent: {
        const key = Settings.o.accent;
        if (root.colours !== "theme")
            return root.worn.main;
        if (key === "custom" && /^#[0-9a-fA-F]{6}$/.test(String(Settings.o.accentCustom ?? "")))
            return Settings.o.accentCustom;
        return root.accents[key] ?? root.accents[root.ryoku ? "sun" : "ice"];
    }
    readonly property color accentTrack: Qt.rgba(accent.r, accent.g, accent.b, 0.18)
    readonly property color textOnAccent: "#0b0d14"

    // ── Glass and frost. Transparency 0 is solid, 100 is clear glass.
    readonly property real glassAlpha: Math.max(0.1, 0.96 - Settings.o.transparency / 100 * 0.86)
    readonly property color glassInk: root.tone(Qt.rgba(0.067, 0.078, 0.110, 1), "surfaceContainerLow", Qt.rgba(0.03, 0.028, 0.025, 1))
    readonly property color glass: Qt.rgba(glassInk.r, glassInk.g, glassInk.b, glassAlpha)
    readonly property color glassWindow: Qt.rgba(glassInk.r, glassInk.g, glassInk.b, Math.min(0.97, glassAlpha + 0.1))
    readonly property real grain: Settings.o.frost / 100 * 0.55
    // Ice plates: a lighter, cooler top fading into the glass, and a bright rim.
    readonly property color glassTopInk: root.tone(Qt.rgba(0.34, 0.41, 0.50, 1), "secondaryContainer", Qt.rgba(0.20, 0.188, 0.172, 1))
    readonly property color glassTop: Qt.rgba(glassTopInk.r, glassTopInk.g, glassTopInk.b, Math.min(0.92, glassAlpha * 0.95))
    readonly property color rim: root.tone(Qt.rgba(0.90, 0.96, 1.0, 0.42), "onSurfaceVariant", Qt.rgba(0.80, 0.77, 0.73, 0.42))
    readonly property color frostLine: root.tone(Qt.rgba(0.90, 0.96, 1.0, 0.16), "onSurfaceVariant", Qt.rgba(0.80, 0.77, 0.73, 0.18))
    // Panels carry text, so they stay dark enough to read over a white
    // window whatever the transparency setting (WuWa's plates are 82-85%).
    readonly property real panelAlpha: Settings.o.solidPanels ? 0.995 : 0.96 - Settings.o.transparency / 100 * 0.14
    readonly property color panelInk: root.tone(Qt.rgba(0.063, 0.094, 0.125, 1), "surfaceContainer", Qt.rgba(0.02, 0.019, 0.017, 1))
    readonly property color panel: Qt.rgba(panelInk.r, panelInk.g, panelInk.b, panelAlpha)
    // The lighter top of a panel's plate.
    readonly property color panelTopInk: root.tone(Qt.rgba(0.11, 0.15, 0.19, 1), "surfaceContainerHigh", Qt.rgba(0.075, 0.070, 0.064, 1))
    readonly property color panelTop: Qt.rgba(panelTopInk.r, panelTopInk.g, panelTopInk.b, panelAlpha)

    // ── Type. A humanist sans at medium weight, as in the game's menus; the
    // Whether a font here can draw Japanese signs; without one the small kanji
    // beside the titles would be empty boxes, so they are left out.
    readonly property bool cjk: Qt.fontFamilies().some(f => /CJK|Noto S(ans|erif) JP|Source Han|IPA|Takao|VL ?Gothic|Sawarabi|M ?PLUS|WenQuanYi|Droid Sans Fallback|Unifont|Yu Gothic|Meiryo|BIZ UD|Zen (Kaku|Maru|Old)/i.test(f))
    // CJK cut when the interface is in Japanese.
    readonly property string sans: Settings.o.font !== "" ? Settings.o.font : (root.ryoku && root.hasGeologica && I18n.lang !== "ja" ? "Geologica" : (I18n.lang === "ja" ? "Noto Sans CJK JP" : "Noto Sans"))
    // Ryoku's own face, where it is installed.
    readonly property bool hasGeologica: root.ryoku && Qt.fontFamilies().includes("Geologica")
    // Without Noto's fixed-width cut, another one that is here; the system's
    // own pick can be a font of icons, without a "/".
    readonly property string mono: {
        const here = Qt.fontFamilies();
        return ["Noto Sans Mono", "DejaVu Sans Mono", "Liberation Mono", "Adwaita Mono", "JetBrains Mono", "Hack", "Fira Code", "Cascadia Mono", "Source Code Pro", "Ubuntu Mono", "Noto Mono"].find(f => here.includes(f)) ?? root.sans;
    }
    readonly property int fsSmall: 12
    readonly property int fsMeta: 13
    readonly property int fsBody: 14
    readonly property int fsTitle: 15
    readonly property int fsPage: 28
    readonly property int fsHero: 56

    // ── Spacing (4 px grid) and radii (nested: inner = outer − padding).
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s5: 20
    readonly property int s6: 24
    readonly property int s8: 32
    readonly property int rCtrl: 6
    readonly property int rBtn: 8
    readonly property int rRow: 10
    readonly property int rCard: 12
    readonly property int rPanel: 14
    readonly property int rWindow: 16

    // ── Bar geometry. Older settings files said "islands" or "strip".
    readonly property string barStyle: ({
            islands: "line",
            strip: "band",
            line: "line",
            band: "band",
            shards: "shards",
            engraved: "engraved"
        })[Settings.o.barStyle] ?? "line"
    // How long the launcher takes to go; its window waits for it.
    readonly property int launcherLeaving: Math.round((Settings.o.launcherStyle !== "simple" && Settings.o.launcherOpening !== "fade" ? 330 : 180) * Theme.k * 100 / Math.max(25, Settings.o.launcherOpenSpeed))
    readonly property int barHeight: barStyle === "band" || barStyle === "engraved" ? 50 : (barStyle === "shards" ? 52 : 54)
    readonly property int barMargin: 0
    readonly property int panelGap: 8

    // ── Motion, on the game's own tokens: 50/100/200/300/500/1000 ms, mostly
    // OutCubic, all scaled by the speed setting; 0 with animations off. The
    // tokens never go below 1 ms. No Animator types anywhere in the shell:
    // Qt's render-thread animators crash when their window hides or closes
    // under them (QQuickAnimatorProxyJob, Qt 6.12). `tools/lint.sh` checks.
    readonly property real k: Settings.o.motion ? 100 / Math.max(25, Settings.o.animSpeed) : 0
    // Whether endless effects run (the stardust, the turning rings, glints,
    // GIFs, the bar's wave): not with animations off, nor in game mode. Game
    // mode leaves k alone, so panels still open as usual and no animation
    // changes its length when a game starts or ends.
    // Endless motion is allowed: not in game mode, and not at rest (see
    // AmbientClock: away from the PC with nothing playing, or no bar visible).
    readonly property bool live: k > 0 && !ShellState.safe && !ShellState.quiet && !AmbientClock.resting
    readonly property int t50: Math.max(1, Math.round(50 * k))
    readonly property int t100: Math.max(1, Math.round(100 * k))
    readonly property int t200: Math.max(1, Math.round(200 * k))
    readonly property int t300: Math.max(1, Math.round(300 * k))
    readonly property int t500: Math.max(1, Math.round(500 * k))
    readonly property int t1000: Math.max(1, Math.round(1000 * k))
    readonly property int fast: t200
    readonly property int menu: t300
    readonly property int enter: t300
    readonly property int stagger: Math.round(40 * k)
    // OutCubic as a bezier, for the components that take a curve.
    readonly property list<real> curve: [0.33, 1, 0.68, 1, 1, 1]

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // Severity for a reading against its limit: 0 normal, 1 warm, 2 critical.
    function severity(value, limit) {
        if (!(limit > 0))
            return 0;
        const r = value / limit;
        return r >= 0.95 ? 2 : (r >= 0.85 ? 1 : 0);
    }
    function severityColor(level) {
        return level === 2 ? root.critical : (level === 1 ? root.warning : root.accent);
    }
}

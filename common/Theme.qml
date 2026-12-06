pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.common

// Design tokens. Every size, color and duration in the shell comes from here,
// so the whole look can be tuned in one place (and from the settings window).
Singleton {
    id: root

    // ── Ink ramp: night, ice, water. Surfaces stay neutral; color lives in the accent.
    readonly property color deepest: "#07080d"
    readonly property color page: "#0b0d14"
    readonly property color card: "#11141c"
    readonly property color raised: "#1a1e28"
    readonly property color text1: "#eef0f5"
    readonly property color text2: "#a3a9b8"
    readonly property color text3: "#7a8296"
    readonly property color hairline: Qt.rgba(0.933, 0.941, 0.961, 0.08)
    readonly property color hairlineStrong: Qt.rgba(0.933, 0.941, 0.961, 0.14)
    readonly property color highlight: Qt.rgba(1, 1, 1, 0.06)
    readonly property color hover: Qt.rgba(0.933, 0.941, 0.961, 0.06)
    readonly property color pressed: Qt.rgba(0.933, 0.941, 0.961, 0.10)
    readonly property color well: Qt.rgba(0.027, 0.031, 0.051, 0.45)

    // Status colors carry state only, always next to an icon and a word.
    readonly property color warning: "#fbb315"
    readonly property color critical: "#e5484d"
    readonly property color good: "#4cc38a"

    // ── Accent: one cool color, used rarely (selection, the wave, one key figure).
    readonly property var accents: ({
            "ice": "#7cc8d4",
            "aurora": "#6fcfa8",
            "amethyst": "#a99beb",
            "ember": "#e8955a"
        })
    readonly property color accent: {
        const key = Settings.o.accent;
        if (key === "wallpaper" && WallAccent.ready)
            return WallAccent.color;
        return root.accents[key] ?? root.accents["ice"];
    }
    readonly property color accentTrack: Qt.rgba(accent.r, accent.g, accent.b, 0.18)
    readonly property color textOnAccent: "#0b0d14"

    // ── Glass and frost. Transparency 0 is solid, 100 is clear glass.
    readonly property real glassAlpha: Math.max(0.1, 0.96 - Settings.o.transparency / 100 * 0.86)
    readonly property color glass: Qt.rgba(0.067, 0.078, 0.110, glassAlpha)
    readonly property color glassWindow: Qt.rgba(0.067, 0.078, 0.110, Math.min(0.97, glassAlpha + 0.1))
    readonly property real grain: Settings.o.frost / 100 * 0.55
    // Ice plates: a lighter, cooler top fading into the glass, and a bright rim.
    readonly property color glassTop: Qt.rgba(0.34, 0.41, 0.50, Math.min(0.92, glassAlpha * 0.95))
    readonly property color rim: Qt.rgba(0.90, 0.96, 1.0, 0.42)
    readonly property color frostLine: Qt.rgba(0.90, 0.96, 1.0, 0.16)

    // ── Type. One family; the Japanese cut when the interface is in Japanese.
    readonly property string sans: Settings.o.font !== "" ? Settings.o.font : (Settings.o.language === "ja" ? "IBM Plex Sans JP" : "IBM Plex Sans")
    readonly property string mono: "IBM Plex Mono"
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

    // ── Bar geometry
    readonly property int barHeight: 40
    readonly property int barMargin: 8
    readonly property int panelGap: 8

    // ── Motion: one curve, a few durations, all scaled by the speed setting.
    readonly property real k: Settings.o.motion ? 100 / Math.max(25, Settings.o.animSpeed) : 0
    readonly property int fast: Math.round(160 * k)
    readonly property int menu: Math.round(200 * k)
    readonly property int enter: Math.round(400 * k)
    readonly property int stagger: Math.round(50 * k)
    readonly property list<real> curve: [0.22, 1, 0.36, 1, 1, 1]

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

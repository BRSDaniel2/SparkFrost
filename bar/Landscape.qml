import QtQuick
import "../common"
import "../services"

// The bar's landscape: a sea cut in lines, the sun by day and the moon by
// night (SkyClock.qml), the weather outside, the season, a mountain and a
// gate. On its own it is the engraved bar's plate; `free` lays it over
// another style's ground, only in the open stretches, in that theme's ink.
ShaderEffect {
    id: root

    // The open stretches either side of the clock and the clock's own box, x
    // from and to.
    property vector2d gapL: Qt.vector2d(0, 0)
    property vector2d gapR: Qt.vector2d(0, 0)
    property vector2d box: Qt.vector2d(0, 0)
    property real born: 1
    // 1: no plate, no scale on its edge.
    property real free: 0
    // With `free`, how dark the ground behind the landscape is.
    property real veil: 0
    readonly property alias ready: sky.ready

    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property vector2d sun: sky.sun
    readonly property vector2d moon: sky.moon
    readonly property vector2d up: Qt.vector2d(sky.sunUp, sky.moonUp)
    readonly property vector2d glow: sky.glow
    readonly property real sunR: sky.sunR
    readonly property vector4d air: Qt.vector4d(sky.cloud, sky.rain, sky.snow, sky.storm)
    readonly property real scene: Settings.o.skyScene ? 1 : 0
    readonly property real big: sky.big
    readonly property vector4d season: sky.season
    readonly property vector2d haze: Qt.vector2d(sky.fog, sky.wind)
    // How hard the branch is shaken: by the wind, and by rain and storm.
    readonly property real gust: Math.min(1, Math.max(sky.wind, 0.8 * sky.rain, sky.storm, 0.3 * sky.snow))
    readonly property real t: pulse.t
    // The way the wind has gone, a sum: a new speed never moves what is
    // already in the sky.
    property real gone: 0
    property real lastT: -1
    onTChanged: {
        const step = root.t - root.lastT;
        if (root.lastT >= 0 && step > 0 && step < 1)
            root.gone = (root.gone + step * sky.wind) % 3600;
        root.lastT = root.t;
    }
    readonly property real solid: root.free > 0 ? root.veil : Math.max(0.80, Theme.glassAlpha + 0.25)
    readonly property real strength: ShellState.openPanel !== "" ? 0.75 : 1
    readonly property real act: Settings.o.reaction === "off" || !Theme.live ? 0 : Sound.act
    readonly property real bass: Sound.bass
    readonly property real beat: Sound.beat
    readonly property vector4d l0: Sound.l0
    readonly property vector4d l1: Sound.l1
    readonly property vector4d l2: Sound.l2
    readonly property vector4d l3: Sound.l3
    readonly property color paper: Theme.deepest
    property color ink: Theme.text2
    // Petals, berries, the gate; and the sun with the maple. A cold accent
    // leaves the warm ones to the theme's gold.
    property color accent: Theme.accent
    readonly property bool cold: Theme.accent.hslHue > 0.2 && Theme.accent.hslHue < 0.88
    property color fire: root.cold ? Theme.warmGold : Theme.accent
    // The wallpaper's colour on the branch, and how much of it.
    readonly property bool dyed: Settings.o.skyBranch === "wallpaper" && WallAccent.ready
    readonly property color dye: root.dyed ? Qt.rgba(WallAccent.color.r, WallAccent.color.g, WallAccent.color.b, 1) : Qt.rgba(1, 1, 1, 0)

    fragmentShader: Qt.resolvedUrl("../shaders/barengrave.frag.qsb")

    readonly property bool listening: pulse.on && Theme.live && Settings.o.reaction !== "off"
    onListeningChanged: Sound.hold(root, root.listening, true)
    Component.onCompleted: Sound.hold(root, root.listening, true)
    Component.onDestruction: Sound.hold(root, false, true)
    Pulse {
        id: pulse
        gentle: true
        anchors.fill: parent
    }
    SkyClock {
        id: sky
        before: root.gapL
        after: root.gapR
        foot: root.height - 4
        born: root.born
    }
}

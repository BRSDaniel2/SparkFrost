import QtQuick
import Quickshell
import "../common"
import "../services"

// The Ryoku edition's bar: a black plate engraved with a sea, line by line.
// The sun crosses it from left to right between six and eighteen, the moon
// through the night; what plays swells the sea out from the clock, which
// stands in a bare box with marked corners. The button is Ryoku's 力.
Item {
    id: bar

    property var screen: null
    // How far the plate has been cut, 0..1.
    property real born: 1
    readonly property real bandH: 46
    readonly property real clockGap: 26
    readonly property real cy: bar.bandH / 2

    implicitHeight: Theme.barHeight

    SystemClock {
        id: sky
        precision: SystemClock.Minutes
        readonly property real hour: sky.date.getHours() + sky.date.getMinutes() / 60
        readonly property bool day: sky.hour >= 6 && sky.hour < 18
        // How far it has come, 0..1.
        readonly property real way: ((sky.hour + 18) % 12) / 12
    }

    ShaderEffect {
        id: plate
        width: parent.width
        height: bar.bandH + 4
        readonly property vector2d size: Qt.vector2d(plate.width, plate.height)
        readonly property vector2d gapL: Qt.vector2d(left.x, left.x + left.width)
        readonly property vector2d gapR: Qt.vector2d(right.x, right.x + right.width)
        readonly property vector2d box: Qt.vector2d(clock.x - 6, clock.x + clock.width + 6)
        readonly property vector2d sun: Qt.vector2d(40 + (bar.width - 80) * sky.way, bar.bandH + 3 - 24 * Math.sin(Math.PI * sky.way))
        readonly property real sunR: 15
        readonly property real day: sky.day ? 1 : 0
        readonly property real t: pulse.t
        readonly property real born: bar.born
        readonly property real solid: Math.max(0.80, Theme.glassAlpha + 0.25)
        readonly property real strength: ShellState.openPanel !== "" ? 0.75 : 1
        readonly property real act: Settings.o.reaction === "off" ? 0 : Sound.act
        readonly property real bass: Sound.bass
        readonly property real beat: Sound.beat
        readonly property vector4d l0: Sound.l0
        readonly property vector4d l1: Sound.l1
        readonly property vector4d l2: Sound.l2
        readonly property vector4d l3: Sound.l3
        readonly property color paper: Theme.deepest
        readonly property color ink: Theme.ryoku ? Theme.khaki : Theme.text2
        readonly property color accent: Theme.accent
        fragmentShader: Qt.resolvedUrl("../shaders/barengrave.frag.qsb")

        readonly property bool listening: pulse.on && Settings.o.reaction !== "off"
        onListeningChanged: Sound.hold(plate, plate.listening, true)
        Component.onCompleted: Sound.hold(plate, plate.listening, true)
        Component.onDestruction: Sound.hold(plate, false, true)
        Pulse {
            id: pulse
            anchors.fill: parent
        }
    }
    Rectangle {
        visible: GraphicsInfo.api === GraphicsInfo.Software
        width: parent.width
        height: bar.bandH
        color: Theme.deepest
    }
    MarkedBox {
        x: clock.x - 2
        y: 5
        width: clock.width + 4
        height: bar.bandH - 11
        lit: clock.open
    }

    RyokuButton {
        id: star
        x: 8
        y: bar.cy - height / 2
        screen: bar.screen
    }
    Workspaces {
        id: ws
        x: star.x + star.width + 4
        y: bar.cy - height / 2
        screen: bar.screen
        look: "tabs"
        markerY: bar.bandH + 1 - y
    }
    Rule {
        id: sep
        vertical: true
        x: ws.x + ws.width + 10
        y: bar.cy - 12
        height: 24
        color: Theme.alpha(Theme.text1, 0.35)
    }
    WindowTitle {
        id: title
        x: sep.x + 14
        y: bar.cy - height / 2
        maxWidth: Math.min(Math.max(120, bar.width * 0.15), clock.x - bar.clockGap - title.x - 30)
    }

    ClockEmblem {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: bar.cy - height / 2
        width: implicitWidth
        height: implicitHeight
        screen: bar.screen
        look: "row"
        ring: false
    }

    Status {
        id: status
        anchors.right: parent.right
        anchors.rightMargin: 8
        y: bar.cy - height / 2
        screen: bar.screen
        squeeze: fit.level
    }
    Stats {
        id: stats
        anchors.right: status.left
        anchors.rightMargin: 14
        y: bar.cy - height / 2
        screen: bar.screen
        look: "pills"
        squeeze: fit.level
    }
    BarFit {
        id: fit
        stats: stats
        status: status
        room: bar.width - 8 - (clock.x + clock.width + bar.clockGap)
        between: 14
    }

    // The free stretches, where the sea is at its strongest.
    Item {
        id: left
        x: (title.visible ? title.x + title.width : sep.x) + 14
        width: Math.max(0, clock.x - 10 - x)
    }
    Item {
        id: right
        x: clock.x + clock.width + 10
        width: Math.max(0, stats.x - 14 - x)
    }
}

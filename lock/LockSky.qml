import QtQuick
import QtQuick.Window
import "../common"

// What stands behind the lock screen, in the edition's own hand: a land of
// ice under the aurora (lockspark.frag), or the sun over the sea
// (lockryoku.frag). Its clock is the wall's, so the copy the shell takes
// apart after unlocking (desktop/Welcome.qml) shows the very same moment.
Item {
    id: root

    property point aim: Qt.point(0, 0)
    property date now: new Date()
    // Px of one unit, and where the clock's middle is.
    property real unit: 1080
    property vector2d centre: Qt.vector2d(root.width / 2, root.height * 0.4)
    property real grown: 1
    property real bad: 0
    property real busy: 0
    property bool want: true
    property real drive: -1

    function typed() {
        root.keyAt = root.t;
    }

    property real keyAt: -10
    property real own: Date.now() / 1000 % 3600
    readonly property real t: root.drive >= 0 ? root.drive : root.own
    readonly property bool ice: !Theme.ryoku
    // The horizon, from the top.
    readonly property real line: 0.735

    Behavior on aim {
        PropertyAnimation {
            duration: Theme.t500 * 2
            easing.type: Easing.OutCubic
        }
    }

    // Sixty steps a second, whatever the screen's own rate; none at rest.
    FrameAnimation {
        property real last: 0
        running: root.want && root.visible && Theme.live && root.Window.visibility !== Window.Hidden
        onTriggered: {
            const t = Date.now() / 1000 % 3600;
            if (Math.abs(t - last) < 0.0145)
                return;
            last = t;
            root.own = t;
        }
    }

    // The land waits for the first frames: the very first time a graphics
    // driver reads its shader it thinks for a second, and the lock must be
    // on the screen before that.
    property int seen: 0
    readonly property bool laid: root.ice && root.seen > 3
    FrameAnimation {
        running: root.ice && !root.laid
        onTriggered: root.seen++
    }

    // ── The land, painted once
    ShaderEffect {
        id: land
        anchors.fill: parent
        visible: false
        readonly property vector2d size: Qt.vector2d(root.width, root.height)
        readonly property real line: root.line
        // A big screen has its rays in its many px.
        readonly property real fine: root.width * root.height * Screen.devicePixelRatio ** 2 > 2500000 ? 1 : Settings.o.lockFine
        readonly property color accent: Theme.rawAccent
        readonly property color deep: Theme.deepest
        readonly property vector4d many: Qt.vector4d(12, 7, 12, 40)
        fragmentShader: root.laid ? Qt.resolvedUrl("../shaders/lockice.frag.qsb") : ""
        onSizeChanged: landKept.scheduleUpdate()
        onAccentChanged: landKept.scheduleUpdate()
    }
    ShaderEffectSource {
        id: landKept
        anchors.fill: parent
        visible: false
        live: false
        smooth: true
        sourceItem: root.laid ? land : null
    }
    // ── The aurora, small
    ShaderEffect {
        id: veil
        width: 480
        height: 240
        visible: false
        readonly property real wide: root.width / Math.max(1, root.height * root.line) * 0.75
        readonly property real t: root.t
        readonly property real grown: root.grown
        readonly property real bad: root.bad
        readonly property color accent: Theme.rawAccent
        fragmentShader: root.ice ? Qt.resolvedUrl("../shaders/lockaurora.frag.qsb") : ""
    }
    ShaderEffectSource {
        id: veilKept
        width: 480
        height: 240
        visible: false
        smooth: true
        sourceItem: root.ice ? veil : null
    }

    ShaderEffect {
        anchors.fill: parent
        readonly property vector2d size: Qt.vector2d(root.width, root.height)
        readonly property vector2d centre: root.centre
        readonly property real unit: root.unit
        readonly property vector2d look: Qt.vector2d(root.aim.x, root.aim.y)
        readonly property real t: root.t
        readonly property real grown: root.grown
        readonly property real key: Math.max(0, Math.min(9, root.t - root.keyAt))
        readonly property real bad: root.bad
        readonly property real busy: root.busy
        readonly property real minute: root.now.getMinutes()
        readonly property color accent: Theme.rawAccent
        readonly property vector4d shift: Theme.shift
        readonly property color gold: Theme.gold
        readonly property color deep: Theme.deepest
        readonly property real line: root.line
        readonly property var land: landKept
        readonly property var veil: veilKept
        fragmentShader: Qt.resolvedUrl(root.ice ? "../shaders/lockspark.frag.qsb" : "../shaders/lockryoku.frag.qsb")
    }
}

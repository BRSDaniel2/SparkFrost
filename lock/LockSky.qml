import QtQuick
import "../common"

// What stands behind the lock screen, in the edition's own hand: ice and
// aurora (lockspark.frag), or the sun over the sea (lockryoku.frag). Its
// clock is the wall's, so the copy the shell takes apart after unlocking
// (desktop/Welcome.qml) shows the very same moment.
ShaderEffect {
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
    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property vector2d look: Qt.vector2d(root.aim.x, root.aim.y)
    readonly property real t: {
        pulse.t;
        if (root.drive >= 0)
            return root.drive;
        return Date.now() / 1000 % 3600;
    }
    readonly property real key: Math.max(0, Math.min(9, root.t - root.keyAt))
    readonly property real minute: root.now.getMinutes()
    readonly property color accent: Theme.accent
    readonly property color gold: Theme.gold
    readonly property color deep: Theme.deepest

    fragmentShader: Qt.resolvedUrl(Theme.ryoku ? "../shaders/lockryoku.frag.qsb" : "../shaders/lockspark.frag.qsb")

    Behavior on aim {
        PropertyAnimation {
            duration: Theme.t500
            easing.type: Easing.OutCubic
        }
    }

    Pulse {
        id: pulse
        anchors.fill: parent
        want: root.want
    }
}

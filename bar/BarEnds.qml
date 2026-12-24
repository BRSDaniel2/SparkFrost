import QtQuick
import "../common"
import "../services"

// Ice on the bar's two ends (barends.frag), under the workspaces and the
// status, up to where the landscape or the sound begins.
ShaderEffect {
    id: root

    // Where the left end stops and the right one starts, x.
    property real from: 0
    property real to: 0

    visible: Settings.o.barEnds > 0
    // A step to new places glides: the groups change width as they work.
    readonly property vector2d ends: Qt.vector2d(root.near, root.far)
    property real near: root.from
    property real far: root.width - root.to
    Behavior on near {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    Behavior on far {
        enabled: Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }
    readonly property vector2d size: Qt.vector2d(root.width, root.height)
    readonly property real t: pulse.t
    readonly property real strength: Settings.o.barEnds / 100
    readonly property bool hears: Settings.o.reaction !== "off" && Theme.live
    readonly property real bass: root.hears ? Math.min(1, Sound.bass * Sound.act) : 0
    readonly property real beat: root.hears ? Sound.beat : -1
    readonly property color paper: Theme.deepest
    readonly property color ink: Theme.text2
    readonly property color accent: Theme.accent
    fragmentShader: Qt.resolvedUrl("../shaders/barends.frag.qsb")

    Pulse {
        id: pulse
        gentle: true
        anchors.fill: parent
    }
}

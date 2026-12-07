import QtQuick

// An ice plate: two cut corners, a cooler lighter top fading into the glass,
// a bright frost rim along the top edge, grain that reads as frost, and now
// and then a slow beam of light through it. Hyprland blurs what is behind.
// One shader draws all of it, so a plate costs no offscreen layers, and
// nothing animates between beams.
Item {
    id: root

    property real cut: 8
    property color tint: Theme.glass
    property color tintTop: Theme.glassTop
    property bool sweep: Settings.o.lightSweep && Theme.k > 0
    property bool frosted: true
    property bool glowEdge: false

    onSweepChanged: {
        if (!root.sweep)
            plate.beam = -1;
    }

    ShaderEffect {
        id: plate

        anchors.fill: parent

        readonly property vector2d size: Qt.vector2d(plate.width, plate.height)
        readonly property real cut: root.cut
        readonly property real grain: root.frosted ? Theme.grain : 0
        property real beam: -1
        readonly property real glowEdge: root.glowEdge ? 1 : 0
        readonly property color tint: root.tint
        readonly property color tintTop: root.tintTop
        readonly property color hair: Theme.hairlineStrong
        readonly property color rim: Theme.rim
        readonly property color accent: Theme.accent

        fragmentShader: Qt.resolvedUrl("../shaders/crystal.frag.qsb")

        SequentialAnimation on beam {
            running: root.sweep && root.visible
            loops: Animation.Infinite
            PauseAnimation {
                duration: 5000 + Math.round(Math.random() * 7000)
            }
            NumberAnimation {
                from: 0
                to: 1
                duration: Math.max(600, 1500 * Theme.k)
                easing.type: Easing.InOutSine
            }
            PropertyAction {
                value: -1
            }
        }
    }
}

import QtQuick

// An ice plate: two cut corners, a cooler lighter top fading into the glass,
// a bright frost rim along the top edge, grain and frost along the edges, and
// now and then a slow beam of light through it. Hyprland blurs what is behind.
// One shader draws all of it, so a plate costs no offscreen layers, and
// nothing animates between beams.
//
// bloom() plays the opening: a four-point flare at the anchor, frost growing
// in from the edges and corners (1.4 s), and two points of light running
// round the outline (1 s). All of it runs on the render thread.
Item {
    id: root

    property real cut: 8
    property color tint: Theme.glass
    property color tintTop: Theme.glassTop
    property bool sweep: Settings.o.lightSweep && Theme.k > 0
    property bool frosted: true
    property bool glowEdge: false
    // 0..1 along the top edge: where the panel opened from.
    property real anchor: 0.5

    function bloom() {
        if (Theme.k <= 0) {
            plate.growth = 1;
            return;
        }
        plate.growth = 0;
        plate.runner = -1;
        flare.opacity = 0;
        opening.restart();
    }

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
        property real growth: 1
        property real runner: -1
        readonly property real anchor: root.anchor
        readonly property color tint: root.tint
        readonly property color tintTop: root.tintTop
        readonly property color hair: Theme.hairlineStrong
        readonly property color rim: Theme.rim
        readonly property color accent: Theme.accent

        fragmentShader: Qt.resolvedUrl("../shaders/crystal.frag.qsb")

    }

    // Now and then a slow beam of light through the plate (12-30 s apart).
    SequentialAnimation {
        running: root.sweep && root.visible
        loops: Animation.Infinite

        PauseAnimation {
            duration: 12000 + Math.round(Math.random() * 18000)
        }
        NumberAnimation {
            target: plate
            property: "beam"
            from: 0
            to: 1
            duration: Math.max(600, 1500 * Theme.k)
            easing.type: Easing.InOutSine
        }
        PropertyAction {
            target: plate
            property: "beam"
            value: -1
        }
    }

    // The flare where the panel opened from.
    Star {
        id: flare
        x: root.anchor * root.width - width / 2
        y: -height / 2
        size: 26
        stretchY: 2
        color: "white"
        glow: 1
        opacity: 0
    }

    ParallelAnimation {
        id: opening

        SequentialAnimation {
            PauseAnimation {
                duration: Theme.t50
            }
            ParallelAnimation {
                OpacityAnimator {
                    target: flare
                    from: 0
                    to: 1
                    duration: 80
                    easing.type: Easing.OutCubic
                }
                ScaleAnimator {
                    target: flare
                    from: 0.4
                    to: 1.1
                    duration: Math.max(1, Theme.t500)
                    easing.type: Easing.OutCubic
                }
            }
            OpacityAnimator {
                target: flare
                from: 1
                to: 0
                duration: Math.max(1, Theme.t500)
                easing.type: Easing.OutCubic
            }
        }
        SequentialAnimation {
            PauseAnimation {
                duration: Math.round(150 * Theme.k)
            }
            UniformAnimator {
                target: plate
                uniform: "growth"
                from: 0
                to: 1
                duration: Math.max(1, Math.round(1400 * Theme.k))
                easing.type: Easing.OutCubic
            }
        }
        SequentialAnimation {
            PauseAnimation {
                duration: Math.round(450 * Theme.k)
            }
            UniformAnimator {
                target: plate
                uniform: "runner"
                from: 0
                to: 1
                duration: Math.max(1, Theme.t1000)
                easing.type: Easing.InOutCubic
            }
            UniformAnimator {
                target: plate
                uniform: "runner"
                from: -1
                to: -1
                duration: 1
            }
        }
    }
}

import QtQuick
import QtQuick.Shapes
import "../common"

// The Terminal button: a gold four-point star with a crescent turning inside
// a dotted ring. The ring and the crescent turn on the ambient clock (the
// same tick as the stardust, not every refresh of the screen); now and then
// a glint crosses the star. Hover brightens it, a click sends a ripple
// out and opens the Terminal menu.
Item {
    id: root

    property var screen: null
    readonly property bool open: ShellState.openPanel === "terminal" && ShellState.panelScreen === root.screen
    readonly property bool alive: root.visible && Theme.k > 0
    readonly property color gold: "#F7E3A3"
    onAliveChanged: AmbientClock.use(root.alive)
    Component.onCompleted: if (root.alive)
        AmbientClock.use(true)
    Component.onDestruction: if (root.alive)
        AmbientClock.use(false)

    implicitWidth: 36
    implicitHeight: 36

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: I18n.t("terminal")
    Keys.onReturnPressed: root.activate()

    function activate() {
        ripple.restart();
        ShellState.toggle("terminal", root.screen, root.mapToItem(null, root.width / 2, 0).x);
    }

    // Dotted ring; every sixth dot brighter.
    Item {
        id: ring
        anchors.centerIn: parent
        width: 32
        height: 32

        Repeater {
            model: 24

            Rectangle {
                required property int index
                readonly property real a: index / 24 * 2 * Math.PI
                width: index % 6 === 0 ? 2.2 : 1.5
                height: width
                radius: width / 2
                x: 16 + 14.5 * Math.cos(a) - width / 2
                y: 16 + 14.5 * Math.sin(a) - height / 2
                color: Theme.alpha(root.gold, index % 6 === 0 ? 0.95 : (root.open || mouse.containsMouse ? 0.6 : 0.38))
            }
        }

        // Once round in 26 s.
        rotation: AmbientClock.t / 26 * 360 % 360
    }

    // The crescent, turning the other way.
    Shape {
        id: crescent
        anchors.centerIn: parent
        width: 24
        height: 24
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(root.gold, 0.8)
            strokeWidth: 1.4
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: "M 12 3 A 9 9 0 0 1 21 12 M 12 21 A 9 9 0 0 1 4.2 16.5"
            }
        }

        // The other way, once round in 11 s.
        rotation: 360 - AmbientClock.t / 11 * 360 % 360
    }

    Star {
        id: star
        anchors.centerIn: parent
        size: 17
        stretchY: 1.35
        color: root.gold
        glow: root.open || mouse.containsMouse ? 1 : 0.55
        scale: mouse.pressed ? 0.9 : (mouse.containsMouse ? 1.08 : 1)

        Behavior on scale {
            ScaleAnimator {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
    }

    // A glint that crosses the star every few seconds.
    Star {
        id: glint
        anchors.centerIn: parent
        size: 17
        stretchY: 1.35
        color: "white"
        opacity: 0

        SequentialAnimation {
            running: root.alive
            loops: Animation.Infinite

            PauseAnimation {
                duration: 4200 + Math.round(Math.random() * 3000)
            }
            OpacityAnimator {
                target: glint
                from: 0
                to: 0.9
                duration: 90
                easing.type: Easing.OutCubic
            }
            OpacityAnimator {
                target: glint
                from: 0.9
                to: 0
                duration: 520
                easing.type: Easing.OutCubic
            }
        }
    }

    // Ripple on click.
    Rectangle {
        id: wave
        anchors.centerIn: parent
        width: 30
        height: 30
        radius: 15
        color: "transparent"
        border.width: 1
        border.color: root.gold
        opacity: 0
    }
    ParallelAnimation {
        id: ripple

        ScaleAnimator {
            target: wave
            from: 0.7
            to: 2.1
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
        OpacityAnimator {
            target: wave
            from: 0.9
            to: 0
            duration: Math.max(1, Theme.t500)
            easing.type: Easing.OutCubic
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activate()
    }
}

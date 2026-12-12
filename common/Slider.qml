import QtQuick

// Horizontal slider in the game's manner: a 1 px rail, a 2 px lit fill and a
// four-point star for the thumb. Hover turns the star and shows the scale;
// dragging (or the wheel) shows the value over it. `level` (0..1, -1 for
// none) draws the live sound behind the fill, fast up and slow down like a
// meter. The value is owned by the caller: bind `value` and write it back
// in `onMoved`.
Item {
    id: root

    property real from: 0
    property real to: 100
    property real value: 0
    property real step: 1
    property real wheelStep: root.step
    property string label: ""
    property real level: -1
    property bool readout: true
    property string unit: ""
    property bool muted: false
    property color fillColor: Theme.text1
    property color starColor: Theme.select
    readonly property real ratio: root.to > root.from ? Math.max(0, Math.min(1, (root.value - root.from) / (root.to - root.from))) : 0
    readonly property bool hot: mouse.containsMouse || mouse.pressed

    signal moved(real value)

    function set(v) {
        const snapped = Math.round(v / root.step) * root.step;
        const bounded = Math.max(root.from, Math.min(root.to, snapped));
        if (bounded !== root.value)
            root.moved(bounded);
    }

    implicitWidth: 200
    implicitHeight: 26
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: root.label
    Keys.onLeftPressed: root.set(root.value - root.step)
    Keys.onRightPressed: root.set(root.value + root.step)

    // Glide to a new value unless a finger is on it.
    property real shown: root.ratio
    Behavior on shown {
        enabled: !mouse.pressed && Theme.k > 0
        NumberAnimation {
            duration: Theme.t200
            easing.type: Easing.OutCubic
        }
    }

    // The meter: quick to rise, slow to fall.
    property real meter: Math.max(0, root.level)
    onLevelChanged: {
        const l = Math.max(0, Math.min(1, root.level));
        root.meter = l > root.meter ? l : root.meter * 0.8 + l * 0.2;
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 1
        color: Theme.alpha(Theme.text1, 0.22)
    }

    // The scale, every tenth, while the pointer is on it.
    Item {
        anchors.fill: parent
        opacity: root.hot || root.activeFocus ? 1 : 0

        Behavior on opacity {
            OpacityAnimator {
                duration: Theme.t200
            }
        }

        Repeater {
            model: 11

            // Placed from the slider's own size: a Repeater's delegate has no
            // parent yet while its bindings first run.
            delegate: Rectangle {
                required property int index
                x: Math.round(index / 10 * (root.width - 1))
                y: Math.round((root.height - height) / 2)
                width: 1
                height: index % 5 === 0 ? 7 : 4
                color: Theme.alpha(Theme.text1, index % 5 === 0 ? 0.42 : 0.26)
            }
        }
    }

    Rectangle {
        visible: root.level >= 0
        anchors.verticalCenter: parent.verticalCenter
        width: root.shown * root.width * root.meter
        height: 5
        color: Theme.alpha(Theme.accent, root.muted ? 0.1 : 0.38)
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: root.shown * root.width
        height: 2
        color: root.muted ? Theme.alpha(root.fillColor, 0.3) : root.fillColor
    }

    Item {
        id: thumb
        x: root.shown * root.width - width / 2
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        height: 22

        Rectangle {
            visible: root.activeFocus
            anchors.centerIn: parent
            width: 17
            height: 17
            rotation: 45
            antialiasing: true
            color: "transparent"
            border.width: 1
            border.color: Theme.khaki
        }

        Star {
            anchors.centerIn: parent
            size: 16
            color: root.muted ? Theme.text3 : root.starColor
            glow: root.muted ? 0 : 1
            rotation: root.hot ? 45 : 0
            scale: mouse.pressed ? 1.3 : (root.hot ? 1.15 : 1)

            Behavior on rotation {
                RotationAnimator {
                    duration: Theme.t300
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                ScaleAnimator {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    Tag {
        anchors.horizontalCenter: thumb.horizontalCenter
        y: thumb.y - height - 2
        text: Math.round(root.value) + root.unit
        shown: root.readout && (mouse.pressed || wheelShow.running)
    }

    Timer {
        id: wheelShow
        interval: 700
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.topMargin: -6
        anchors.bottomMargin: -6
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(mx) {
            const r = Math.max(0, Math.min(1, mx / Math.max(1, root.width)));
            return root.from + r * (root.to - root.from);
        }

        onPressed: mouse => root.set(valueAt(mouse.x))
        onPositionChanged: mouse => {
            if (pressed)
                root.set(valueAt(mouse.x));
        }
        onWheel: wheel => {
            root.set(root.value + (wheel.angleDelta.y > 0 ? root.wheelStep : -root.wheelStep));
            wheelShow.restart();
        }
    }
}

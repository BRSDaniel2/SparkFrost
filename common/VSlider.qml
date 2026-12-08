import QtQuick

// Vertical slider centred on zero, for the equalizer (−12 … +12 dB), in the
// same language as Slider: a 1 px rail, a gold zero mark, a 2 px lit fill
// from zero to the value and a star for the thumb that shows its value
// while dragged. Double-click returns it to zero.
Item {
    id: root

    property real from: -12
    property real to: 12
    property real value: 0
    property real step: 0.5
    property string label: ""
    property bool dim: false
    readonly property real ratio: (root.value - root.from) / (root.to - root.from)
    readonly property real zeroRatio: (0 - root.from) / (root.to - root.from)
    readonly property bool hot: mouse.containsMouse || mouse.pressed

    signal moved(real value)

    function set(v) {
        const snapped = Math.round(v / root.step) * root.step;
        const bounded = Math.max(root.from, Math.min(root.to, snapped));
        if (bounded !== root.value)
            root.moved(bounded);
    }

    implicitWidth: 24
    implicitHeight: 120
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: root.label
    Keys.onUpPressed: root.set(root.value + root.step)
    Keys.onDownPressed: root.set(root.value - root.step)

    property real shown: root.ratio
    Behavior on shown {
        enabled: !mouse.pressed && Theme.k > 0
        NumberAnimation {
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 1
        height: parent.height
        color: Theme.alpha(Theme.text1, 0.22)
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (1 - root.zeroRatio) * root.height
        width: root.hot ? 14 : 10
        height: 1
        color: Theme.alpha(Theme.gold, 0.75)
    }

    Rectangle {
        readonly property real fillTop: (1 - Math.max(root.shown, root.zeroRatio)) * root.height
        readonly property real fillBottom: (1 - Math.min(root.shown, root.zeroRatio)) * root.height
        anchors.horizontalCenter: parent.horizontalCenter
        y: fillTop
        width: 2
        height: Math.max(0, fillBottom - fillTop)
        color: root.dim ? Theme.alpha(Theme.text1, 0.35) : Theme.text1
    }

    Item {
        id: thumb
        anchors.horizontalCenter: parent.horizontalCenter
        y: (1 - root.shown) * root.height - height / 2
        width: 22
        height: 22

        Rectangle {
            visible: root.activeFocus
            anchors.centerIn: parent
            width: 15
            height: 15
            rotation: 45
            antialiasing: true
            color: "transparent"
            border.width: 1
            border.color: Theme.khaki
        }

        Star {
            anchors.centerIn: parent
            size: 14
            color: root.dim ? Theme.text3 : Theme.select
            glow: root.dim ? 0 : 1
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
        text: (root.value > 0 ? "+" : "") + root.value
        shown: mouse.pressed
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        anchors.leftMargin: -8
        anchors.rightMargin: -8
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(my) {
            const r = 1 - Math.max(0, Math.min(1, my / Math.max(1, root.height)));
            return root.from + r * (root.to - root.from);
        }

        onPressed: mouse => root.set(valueAt(mouse.y))
        onPositionChanged: mouse => {
            if (pressed)
                root.set(valueAt(mouse.y));
        }
        onDoubleClicked: root.set(0)
        onWheel: wheel => root.set(root.value + (wheel.angleDelta.y > 0 ? root.step : -root.step))
    }
}

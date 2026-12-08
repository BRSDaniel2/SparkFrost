import QtQuick

// The sound-wave marker  -|•|-  that sits outside a selected item. While
// `live` (music playing) its dot breathes.
Item {
    id: root

    property color color: Theme.khaki
    property bool live: false

    implicitWidth: 22
    implicitHeight: 12

    Rectangle { x: 0; y: 5.5; width: 5; height: 1; color: root.color }
    Rectangle { x: 6; y: 2; width: 1; height: 8; color: root.color }
    Rectangle {
        id: dot
        x: 9
        y: 4
        width: 4
        height: 4
        radius: 2
        color: root.color
    }
    Rectangle { x: 15; y: 2; width: 1; height: 8; color: root.color }
    Rectangle { x: 17; y: 5.5; width: 5; height: 1; color: root.color }

    SequentialAnimation {
        running: root.live && root.visible && Theme.k > 0
        loops: Animation.Infinite
        onRunningChanged: {
            if (!running)
                dot.scale = 1;
        }

        ScaleAnimator {
            target: dot
            from: 1
            to: 1.7
            duration: Math.round(380 * Theme.k)
            easing.type: Easing.OutCubic
        }
        ScaleAnimator {
            target: dot
            from: 1.7
            to: 1
            duration: Math.round(720 * Theme.k)
            easing.type: Easing.InOutSine
        }
        PauseAnimation {
            duration: Math.round(260 * Theme.k)
        }
    }
}

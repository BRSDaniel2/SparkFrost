import QtQuick
import qs.common

// Vertical slider centred on zero, for the equalizer (−12 … +12 dB).
Item {
    id: root

    property real from: -12
    property real to: 12
    property real value: 0
    property real step: 0.5
    property string label: ""
    readonly property real ratio: (root.value - root.from) / (root.to - root.from)
    readonly property real zeroRatio: (0 - root.from) / (root.to - root.from)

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

    Rectangle {
        id: track
        anchors.horizontalCenter: parent.horizontalCenter
        width: 4
        height: parent.height
        radius: 2
        color: Theme.alpha(Theme.text1, 0.12)

        // Fill from the zero line to the value.
        Rectangle {
            readonly property real fillTop: (1 - Math.max(root.ratio, root.zeroRatio)) * track.height
            readonly property real fillBottom: (1 - Math.min(root.ratio, root.zeroRatio)) * track.height
            y: fillTop
            width: parent.width
            height: Math.max(0, fillBottom - fillTop)
            radius: 2
            color: Theme.accent
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: (1 - root.zeroRatio) * root.height
        width: 12
        height: 1
        color: Theme.text3
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 20
        height: 12
        radius: 4
        y: (1 - root.ratio) * (root.height - height)
        color: Theme.text1
        border.width: root.activeFocus ? 2 : 0
        border.color: Theme.accent
    }

    MouseArea {
        anchors.fill: parent
        anchors.leftMargin: -6
        anchors.rightMargin: -6
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(my) {
            const r = 1 - Math.max(0, Math.min(1, (my - 6) / Math.max(1, root.height - 12)));
            return root.from + r * (root.to - root.from);
        }

        onPressed: mouse => {
            root.forceActiveFocus();
            root.set(valueAt(mouse.y));
        }
        onPositionChanged: mouse => {
            if (pressed)
                root.set(valueAt(mouse.y));
        }
        onDoubleClicked: root.set(0)
        onWheel: wheel => root.set(root.value + (wheel.angleDelta.y > 0 ? root.step : -root.step))
    }
}

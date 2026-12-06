import QtQuick
import qs.common

// Horizontal slider. The value is owned by the caller: bind `value` and
// write it back in `onMoved`.
Item {
    id: root

    property real from: 0
    property real to: 100
    property real value: 0
    property real step: 1
    property string label: ""
    readonly property real ratio: root.to > root.from ? Math.max(0, Math.min(1, (root.value - root.from) / (root.to - root.from))) : 0

    signal moved(real value)

    function set(v) {
        const snapped = Math.round(v / root.step) * root.step;
        const bounded = Math.max(root.from, Math.min(root.to, snapped));
        if (bounded !== root.value)
            root.moved(bounded);
    }

    implicitWidth: 200
    implicitHeight: 24
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: root.label
    Keys.onLeftPressed: root.set(root.value - root.step)
    Keys.onRightPressed: root.set(root.value + root.step)

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 4
        radius: 2
        color: Theme.alpha(Theme.text1, 0.12)

        Rectangle {
            width: root.ratio * parent.width
            height: parent.height
            radius: 2
            color: Theme.accent
        }
    }

    Rectangle {
        width: 12
        height: 20
        radius: 4
        x: root.ratio * (root.width - width)
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.text1
        border.width: root.activeFocus ? 2 : 0
        border.color: Theme.accent
    }

    MouseArea {
        anchors.fill: parent
        anchors.topMargin: -6
        anchors.bottomMargin: -6
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        function valueAt(mx) {
            const r = Math.max(0, Math.min(1, (mx - 6) / Math.max(1, root.width - 12)));
            return root.from + r * (root.to - root.from);
        }

        onPressed: mouse => {
            root.forceActiveFocus();
            root.set(valueAt(mouse.x));
        }
        onPositionChanged: mouse => {
            if (pressed)
                root.set(valueAt(mouse.x));
        }
        onWheel: wheel => root.set(root.value + (wheel.angleDelta.y > 0 ? root.step : -root.step))
    }
}

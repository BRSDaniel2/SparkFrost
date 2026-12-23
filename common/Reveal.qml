import QtQuick

// Content that enters with its panel: it rises a few pixels and fades in,
// `order` stagger steps after the plate's flare. Every opening of a panel
// (ShellState.panelEpoch) plays it again. Render thread only, so it stays
// smooth while the panel's content is still being built.
Item {
    id: root

    default property alias content: inner.data
    property int order: 0
    property real rise: 8

    implicitWidth: inner.childrenRect.width
    implicitHeight: inner.childrenRect.height

    function play() {
        if (Theme.k <= 0) {
            anim.stop();
            inner.opacity = 1;
            inner.y = 0;
            return;
        }
        inner.opacity = 0;
        inner.y = root.rise;
        anim.restart();
    }

    Component.onCompleted: root.play()

    Connections {
        target: ShellState
        function onPanelEpochChanged() {
            root.play();
        }
    }

    Item {
        id: inner
        width: root.width
        height: root.height
    }

    SequentialAnimation {
        id: anim

        PauseAnimation {
            duration: Math.round(110 * Theme.k) + root.order * Theme.stagger
        }
        ParallelAnimation {
            NumberAnimation {
                property: "opacity"
                target: inner
                from: 0
                to: 1
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                property: "y"
                target: inner
                from: root.rise
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
        }
    }
}

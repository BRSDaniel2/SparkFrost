import QtQuick

// A quick toggle as in the Terminal grid: a bare line icon over its label,
// no tile. Hover draws a warm 1 px edge; on is the game's selection, a 2 px
// khaki frame that settles into place, with pale-yellow icon and label.
// Turning on also sends a gleam across, a spark from the corner and a small
// pop of the icon; every press leaves a ripple where it landed.
Item {
    id: root

    property string icon: ""
    property string text: ""
    property bool on: false
    property bool usable: true

    signal clicked

    implicitWidth: 112
    implicitHeight: 62
    opacity: root.usable ? 1 : 0.45
    scale: mouse.pressed ? 0.96 : 1
    activeFocusOnTab: root.usable
    Accessible.role: Accessible.CheckBox
    Accessible.name: root.text
    Accessible.checked: root.on
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Behavior on scale {
        ScaleAnimator {
            duration: Theme.t100
            easing.type: Easing.OutCubic
        }
    }

    onOnChanged: {
        if (!root.on || Theme.k <= 0)
            return;
        sheen.play();
        sparks.burst();
        pop.restart();
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.lift, 0.32)
        border.width: 1
        border.color: Theme.hoverEdge
        opacity: mouse.containsMouse && !root.on ? 1 : 0

        Behavior on opacity {
            OpacityAnimator {
                duration: Theme.t200
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.lift, 0.6)
        border.width: 2
        border.color: Theme.khaki
        opacity: root.on ? 1 : 0
        scale: root.on ? 1 : 1.07

        Behavior on opacity {
            OpacityAnimator {
                duration: Theme.t200
            }
        }
        Behavior on scale {
            ScaleAnimator {
                duration: Theme.t300
                easing.type: Easing.OutBack
            }
        }
    }

    Rectangle {
        visible: root.activeFocus
        anchors.fill: parent
        anchors.margins: -3
        color: "transparent"
        border.width: 1
        border.color: Theme.khaki
    }

    Sheen {
        id: sheen
        color: Qt.rgba(1, 0.97, 0.82, 0.16)
    }

    Icon {
        id: glyph
        anchors.horizontalCenter: parent.horizontalCenter
        y: 10
        name: root.icon
        size: 22
        stroke: 1.4
        color: root.on || mouse.containsMouse ? Theme.select : Theme.text2

        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    Txt {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 38
        width: Math.min(implicitWidth, root.width - 8)
        horizontalAlignment: Text.AlignHCenter
        text: root.text
        font.pixelSize: 12
        weight: Font.Medium
        color: root.on || mouse.containsMouse ? Theme.select : Theme.text1

        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    Sparks {
        id: sparks
        x: root.width - 11
        y: 10
        spread: 13
        spark: 5
        flareSize: 13
    }

    Ripple {
        id: ripple
        size: 70
        color: Theme.khaki
    }

    SequentialAnimation {
        id: pop

        ScaleAnimator {
            target: glyph
            from: 0.7
            to: 1.18
            duration: Math.max(1, Theme.t200)
            easing.type: Easing.OutCubic
        }
        ScaleAnimator {
            target: glyph
            from: 1.18
            to: 1
            duration: Math.max(1, Theme.t200)
            easing.type: Easing.InOutQuad
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.usable
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            ripple.burst(mouse.x, mouse.y);
            root.clicked();
        }
    }
}

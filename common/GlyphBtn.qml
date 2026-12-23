import QtQuick

// A bare icon button in the game's manner: no tile. Hover lights the glyph
// and draws a diamond edge behind it; a press leaves a diamond ripple.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property real iconSize: 18
    property bool active: false
    // Red glyph for a state worth noticing (muted).
    property bool alert: false
    property color iconColor: root.alert ? Theme.badge : (root.active || mouse.containsMouse || root.activeFocus ? Theme.select : Theme.text2)

    signal clicked

    implicitWidth: root.iconSize + 14
    implicitHeight: root.iconSize + 14
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.press()
    Keys.onSpacePressed: root.press()

    function press() {
        ripple.burstCentre();
        root.clicked();
    }

    Rectangle {
        anchors.centerIn: parent
        width: root.iconSize + 4
        height: width
        rotation: 45
        antialiasing: true
        color: root.active ? Theme.alpha(Theme.lift, 0.6) : "transparent"
        border.width: 1
        border.color: root.active ? Theme.khaki : Theme.hoverEdge
        opacity: mouse.containsMouse || root.activeFocus || root.active ? 1 : 0
        scale: mouse.pressed ? 0.88 : (mouse.containsMouse || root.active ? 1 : 0.6)

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t200
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutBack
            }
        }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.iconColor

        Behavior on color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }

    Ripple {
        id: ripple
        size: root.width + 12
        diamond: true
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.press()
    }
}

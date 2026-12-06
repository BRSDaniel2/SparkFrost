import QtQuick
import qs.common

// Text button. Primary is off-white with dark text; secondary is a raised
// surface with a hairline. No glow, no gradient.
Rectangle {
    id: root

    property string text: ""
    property string icon: ""
    property bool primary: false
    property bool selected: false
    property bool enabledState: true
    property int size: 32

    signal clicked

    implicitHeight: root.size
    implicitWidth: row.implicitWidth + (root.size >= 40 ? 40 : 24)
    radius: Theme.rBtn
    opacity: root.enabledState ? 1 : 0.5
    color: {
        if (root.primary)
            return mouse.pressed ? "#d9dce4" : (mouse.containsMouse ? "#ffffff" : Theme.text1);
        if (root.selected)
            return Theme.alpha(Theme.text1, 0.12);
        return mouse.pressed ? Theme.pressed : (mouse.containsMouse ? Theme.alpha(Theme.raised, 1) : Theme.alpha(Theme.raised, 0.85));
    }
    border.width: root.activeFocus ? 2 : 1
    border.color: root.activeFocus ? Theme.accent : (root.primary ? "transparent" : (root.selected ? Theme.hairlineStrong : Theme.hairline))
    scale: mouse.pressed ? 0.97 : 1

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.text
    Keys.onReturnPressed: if (root.enabledState)
        root.clicked()
    Keys.onSpacePressed: if (root.enabledState)
        root.clicked()

    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }
    Behavior on scale {
        NumberAnimation {
            duration: Theme.fast
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: Theme.s2

        Icon {
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 16
            color: root.primary ? Theme.textOnAccent : Theme.text1
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            weight: root.primary ? Font.Medium : Font.Normal
            font.pixelSize: root.size >= 40 ? Theme.fsBody : Theme.fsMeta
            color: root.primary ? Theme.textOnAccent : (root.selected ? Theme.text1 : Theme.text1)
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabledState
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

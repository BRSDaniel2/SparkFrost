import QtQuick
import "../common"

// A clickable segment inside an island: icon + mono figure, or any content.
Rectangle {
    id: root

    default property alias content: row.data
    property string icon: ""
    property color iconColor: Theme.text3
    property string text: ""
    property color textColor: Theme.text2
    property bool mono: true
    property bool active: false
    property string label: root.text
    property int minTextWidth: 0

    signal clicked(real centerX)
    signal scrolled(int delta)

    implicitHeight: 28
    implicitWidth: row.implicitWidth + Theme.s3
    radius: Theme.rCtrl
    color: mouse.pressed ? Theme.pressed : ((mouse.containsMouse || root.active) ? Theme.hover : "transparent")
    border.width: root.activeFocus ? 2 : 0
    border.color: Theme.accent

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.clicked(root.mapToItem(null, root.width / 2, 0).x)

    Behavior on color {
        ColorAnimation {
            duration: Theme.fast
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Icon {
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 16
            color: root.iconColor
        }
        Txt {
            visible: root.text !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(implicitWidth, root.minTextWidth)
            text: root.text
            mono: root.mono
            color: root.textColor
            font.pixelSize: root.mono ? Theme.fsSmall : Theme.fsBody
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked(root.mapToItem(null, root.width / 2, 0).x)
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }
}

import QtQuick
import "../common"

// Something on the bar you can click: no tile around it. Hover draws a warm
// hairline under it; an open panel keeps a khaki one. Click reports the
// centre x on screen, so the panel can open under it.
Item {
    id: root

    default property alias content: row.data
    property bool active: false
    property string label: ""
    readonly property bool hovered: mouse.containsMouse

    signal clicked(real centerX)
    signal rightClicked(real centerX)
    signal middleClicked
    signal scrolled(int delta)

    implicitWidth: row.implicitWidth + 12
    implicitHeight: 30

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: root.label
    Keys.onReturnPressed: root.clicked(root.mapToItem(null, root.width / 2, 0).x)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - 3
        width: root.active || root.hovered || root.activeFocus ? row.implicitWidth : 0
        height: root.active ? 2 : 1
        color: root.active ? Theme.khaki : Theme.hoverEdge

        Behavior on width {
            NumberAnimation {
                duration: Theme.t200
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => {
            const x = root.mapToItem(null, root.width / 2, 0).x;
            if (mouse.button === Qt.RightButton)
                root.rightClicked(x);
            else if (mouse.button === Qt.MiddleButton)
                root.middleClicked();
            else
                root.clicked(x);
        }
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }
}

import QtQuick

// A list row in the game's language: square corners, a 1 px border. Hover
// warms the border; selected is a 2 px khaki border with pale-yellow text
// and the sound-wave marker outside the left edge. No glow, no fill flood.
Item {
    id: root

    default property alias content: body.data
    property bool selected: false
    property bool marker: true
    readonly property bool hovered: mouse.containsMouse

    signal clicked

    implicitHeight: 56

    Marker {
        x: -28
        anchors.verticalCenter: parent.verticalCenter
        visible: root.marker && root.selected
    }
    Rectangle {
        anchors.fill: parent
        color: root.selected ? Theme.alpha(Theme.lift, 0.92) : Theme.alpha(Theme.raised, root.hovered ? 0.96 : 0.88)
        border.width: root.selected ? 2 : 1
        border.color: root.selected ? Theme.khaki : (root.hovered ? Theme.hoverEdge : Theme.hairline)

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.t200
            }
        }
    }
    Item {
        id: body
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onClicked: root.clicked()
        z: -1
    }
}

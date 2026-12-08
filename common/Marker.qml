import QtQuick

// The sound-wave marker  -|•|-  that sits outside a selected item.
Item {
    id: root

    property color color: Theme.khaki

    implicitWidth: 22
    implicitHeight: 12

    Rectangle { x: 0; y: 5.5; width: 5; height: 1; color: root.color }
    Rectangle { x: 6; y: 2; width: 1; height: 8; color: root.color }
    Rectangle { x: 9; y: 4; width: 4; height: 4; radius: 2; color: root.color }
    Rectangle { x: 15; y: 2; width: 1; height: 8; color: root.color }
    Rectangle { x: 17; y: 5.5; width: 5; height: 1; color: root.color }
}

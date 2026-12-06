import QtQuick
import "../common"

// "Label ........ value" with the value in mono, right-aligned.
Item {
    id: root

    property string label: ""
    property string value: ""
    property color valueColor: Theme.text1

    implicitHeight: 28
    implicitWidth: 300

    Txt {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.45
        text: root.label
        color: Theme.text2
    }
    Txt {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.55
        horizontalAlignment: Text.AlignRight
        text: root.value
        mono: true
        color: root.valueColor
    }
}

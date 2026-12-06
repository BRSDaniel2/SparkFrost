import QtQuick
import "../common"

// Label and description on the left, the control on the right, a hairline
// under every row but the last. Rows rise in one after another.
Item {
    id: root

    property string label: ""
    property string desc: ""
    property int index: 0
    property bool last: false
    property real baseDelay: 0
    default property alias control: slot.data

    width: parent ? parent.width : 400
    implicitHeight: Math.max(64, texts.implicitHeight + 2 * Theme.s3, slot.childrenRect.height + 2 * Theme.s3)
    opacity: Theme.k > 0 ? 0 : 1
    transform: Translate {
        id: shift
        y: Theme.k > 0 ? 8 : 0
    }

    Component.onCompleted: if (Theme.k > 0)
        enter.start()

    SequentialAnimation {
        id: enter
        PauseAnimation {
            duration: root.baseDelay + Math.min(6, root.index) * Theme.stagger
        }
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                to: 1
                duration: Theme.enter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
            NumberAnimation {
                target: shift
                property: "y"
                to: 0
                duration: Theme.enter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
    }

    Column {
        id: texts
        anchors.left: parent.left
        anchors.leftMargin: Theme.s5
        anchors.right: slot.left
        anchors.rightMargin: Theme.s6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Txt {
            width: parent.width
            text: root.label
            weight: Font.Medium
        }
        Txt {
            visible: root.desc !== ""
            width: parent.width
            text: root.desc
            font.pixelSize: Theme.fsMeta
            color: Theme.text3
            wrapMode: Text.Wrap
        }
    }

    Item {
        id: slot
        anchors.right: parent.right
        anchors.rightMargin: Theme.s5
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }

    Rectangle {
        visible: !root.last
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.hairline
    }
}

import QtQuick
import "../common"
import "../services"

// A notification inside the control center: compact, dismissable.
Rectangle {
    id: root

    property var notification: null

    implicitHeight: col.implicitHeight + 2 * Theme.s3
    radius: Theme.rRow
    color: mouse.containsMouse ? Theme.hover : Theme.alpha(Theme.deepest, 0.35)
    border.width: 1
    border.color: Theme.hairline

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
    }

    Column {
        id: col
        anchors.left: parent.left
        anchors.right: dismiss.left
        anchors.top: parent.top
        anchors.margins: Theme.s3
        spacing: 2

        Txt {
            width: parent.width
            text: root.notification?.appName ?? ""
            font.pixelSize: Theme.fsMeta
            color: Theme.text3
        }
        Txt {
            width: parent.width
            text: root.notification?.summary ?? ""
            weight: Font.Medium
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: root.notification?.body ?? ""
            color: Theme.text2
            wrapMode: Text.Wrap
            maximumLineCount: 2
        }
    }

    IconBtn {
        id: dismiss
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.s2
        icon: "x"
        iconSize: 14
        label: I18n.t("dismiss")
        opacity: mouse.containsMouse || activeFocus ? 1 : 0.5
        onClicked: Notifs.dismiss(root.notification)
    }
}

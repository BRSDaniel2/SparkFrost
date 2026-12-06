import QtQuick
import "../common"

// Title on the left, an optional quiet note, and the close button.
Item {
    id: root

    property string title: ""
    property string note: ""
    default property alias extra: extraRow.data

    implicitHeight: 32
    implicitWidth: 300

    Txt {
        id: titleText
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        weight: Font.Medium
        font.pixelSize: Theme.fsTitle
    }

    Row {
        anchors.right: close.left
        anchors.rightMargin: Theme.s2
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.s2

        Row {
            id: extraRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s2
        }
        Txt {
            visible: root.note !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.note
            mono: true
            color: Theme.text3
        }
    }

    IconBtn {
        id: close
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        icon: "x"
        iconSize: 16
        label: I18n.t("close")
        onClicked: ShellState.close()
    }
}

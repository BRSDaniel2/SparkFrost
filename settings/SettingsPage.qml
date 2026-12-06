import QtQuick
import "../common"

// A settings page: title, one line on what it controls, then a card of rows.
Flickable {
    id: root

    property string title: ""
    property string desc: ""
    property real baseDelay: 0
    default property alias rows: list.data

    contentHeight: col.implicitHeight + Theme.s8
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: col
        width: root.width
        spacing: Theme.s6

        Column {
            width: parent.width
            spacing: Theme.s1

            Txt {
                text: root.title
                font.pixelSize: Theme.fsPage
                weight: Font.Medium
            }
            Txt {
                width: parent.width
                text: root.desc
                color: Theme.text2
                wrapMode: Text.Wrap
            }
        }

        Rectangle {
            width: parent.width
            height: list.implicitHeight
            radius: Theme.rCard
            color: Theme.well
            border.width: 1
            border.color: Theme.hairline

            Column {
                id: list
                width: parent.width
            }
        }
    }
}

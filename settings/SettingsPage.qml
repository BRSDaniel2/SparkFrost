import QtQuick
import "../common"

// A settings page, laid out like Ryoku's QS Bar Settings: a breadcrumb, the
// title with its kanji, one line on what the page controls, an optional live
// preview, then numbered sections.
Flickable {
    id: root

    property string title: ""
    property string kana: ""
    property string desc: ""
    property real baseDelay: 0
    property Component preview: null
    default property alias sections: list.data

    contentHeight: col.implicitHeight + Theme.s8
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: col
        width: root.width
        spacing: Theme.s5

        Column {
            width: parent.width
            spacing: 6

            Row {
                spacing: 8

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 1
                    color: Theme.text3
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "SPARKFROST  //  " + I18n.t("settings").toUpperCase()
                    mono: true
                    font.pixelSize: 10
                    font.letterSpacing: 2
                    color: Theme.text3
                }
            }
            Row {
                spacing: 12

                Txt {
                    id: titleText
                    text: root.title
                    font.pixelSize: Theme.fsPage
                    weight: Font.DemiBold
                }
                Txt {
                    anchors.baseline: titleText.baseline
                    visible: root.kana !== ""
                    text: root.kana
                    font.pixelSize: 18
                    color: Theme.gold
                }
            }
            Txt {
                width: parent.width
                text: root.desc
                color: Theme.text2
                wrapMode: Text.Wrap
            }
        }

        Rectangle {
            visible: root.preview !== null
            width: parent.width
            height: visible ? previewLoader.implicitHeight + 2 * Theme.s4 : 0
            color: Theme.alpha(Theme.deepest, 0.5)
            border.width: 1
            border.color: Theme.hairline

            Loader {
                id: previewLoader
                x: Theme.s4
                y: Theme.s4
                width: parent.width - 2 * Theme.s4
                sourceComponent: root.preview
            }
        }

        Column {
            id: list
            width: parent.width
            spacing: Theme.s4
        }
    }
}

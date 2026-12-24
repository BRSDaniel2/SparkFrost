import QtQuick
import "../common"
import "SettingsIndex.js" as Index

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
    readonly property bool settingsPage: true
    // On the search page (FindPage.qml): the keys to show, and nothing else.
    property var only: null
    property string pageKey: ""
    readonly property bool finding: root.only !== null
    readonly property real foundHeight: list.implicitHeight < 1 ? 0 : col.implicitHeight
    signal tagPicked(string tag)
    signal opened
    function tagsOf(key) {
        return Index.tagsOf(root.pageKey, key);
    }
    interactive: !root.finding
    default property alias sections: list.data

    contentHeight: col.implicitHeight + Theme.s8
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: col
        width: root.width
        spacing: Theme.s5

        // Which page these were found on; a click goes there.
        Item {
            visible: root.finding
            width: parent.width
            height: 24

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                DiamondMark {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 7
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.title
                    font.pixelSize: Theme.fsTitle
                    weight: Font.DemiBold
                    color: there.containsMouse ? Theme.select : Theme.text1
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Theme.cjk ? root.kana : ""
                    font.pixelSize: 12
                    color: Theme.gold
                }
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronRight"
                    size: 12
                    color: Theme.text3
                }
            }
            MouseArea {
                id: there
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.opened()
            }
        }
        Column {
            visible: !root.finding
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
                    visible: root.kana !== "" && Theme.cjk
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
            visible: root.preview !== null && !root.finding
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
                sourceComponent: root.finding ? null : root.preview
            }
        }

        Column {
            id: list
            width: parent.width
            spacing: Theme.s4
        }
    }
}

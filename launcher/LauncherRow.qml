pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"
import "../services/AppSearch.js" as Find

// One line of the launcher's list: a heading, a row of tiles or covers, or a
// result. `line` is what LauncherPlate.build() made; `plate` picks and opens.
Item {
    id: root

    property var line: null
    property int at: 0
    property var plate: null
    readonly property string kind: root.line?.kind ?? ""
    readonly property bool current: root.plate.row === root.at

    // ── Heading
    Loader {
        anchors.fill: parent
        active: root.kind === "head"
        sourceComponent: Item {
            Txt {
                id: head
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 7
                text: String(root.line.text).toUpperCase()
                font.pixelSize: 11
                font.letterSpacing: 2.4
                weight: Font.DemiBold
                color: Theme.gold
            }
            Rule {
                anchors.verticalCenter: head.verticalCenter
                x: head.width + 14
                width: parent.width - x - 4
                color: Theme.alpha(Theme.text1, 0.18)
            }
        }
    }

    // ── Tiles and covers
    Loader {
        anchors.fill: parent
        active: root.kind === "tiles" || root.kind === "covers"
        sourceComponent: Item {
            Repeater {
                model: root.line?.items?.length ?? 0
                delegate: Item {
                    id: cell
                    required property int index
                    readonly property var item: root.line?.items?.[cell.index] ?? null
                    readonly property bool picked: root.current && root.plate.col === cell.index
                    width: root.width / (root.line?.per ?? 1)
                    height: root.height
                    x: cell.index * width

                    Loader {
                        anchors.fill: parent
                        active: root.kind === "tiles"
                        sourceComponent: Tile {
                            item: cell.item
                            picked: cell.picked
                        }
                    }
                    Loader {
                        anchors.fill: parent
                        active: root.kind === "covers"
                        sourceComponent: GameCover {
                            item: cell.item
                            picked: cell.picked
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        // Moving picks; a list that scrolls under a still pointer does not.
                        onPositionChanged: mouse => root.plate.point(root.at, cell.index, mapToItem(null, mouse.x, mouse.y))
                        onClicked: mouse => root.plate.press(root.at, cell.index, mouse.button)
                    }
                }
            }
        }
    }

    // ── A result
    Loader {
        anchors.fill: parent
        active: root.kind === "item"
        sourceComponent: Item {
            id: result
            readonly property var item: root.line?.items?.[0] ?? null
            readonly property int running: result.item?.kind === "window" ? 0 : Apps.windowsOf(result.item).length
            readonly property bool big: result.item?.kind === "sum"

            AppIcon {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                item: result.item
                size: 34
                lit: root.current
                clip: true
                scale: root.current ? 1.1 : 1
                Behavior on scale {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutBack
                    }
                }
            }
            Column {
                x: 60 + (root.current ? 4 : 0)
                anchors.verticalCenter: parent.verticalCenter
                width: tail.x - x - 12
                spacing: 1

                Behavior on x {
                    NumberAnimation {
                        duration: Theme.t200
                        easing.type: Easing.OutCubic
                    }
                }
                Txt {
                    width: parent.width
                    textFormat: Text.StyledText
                    text: Find.marked(result.item?.title ?? "", result.item?.marks, String(Theme.accent))
                    font.pixelSize: result.big ? 20 : 15
                    weight: result.big ? Font.DemiBold : Font.Medium
                    color: root.current ? Theme.select : Theme.text1
                }
                Txt {
                    width: parent.width
                    visible: text !== ""
                    text: result.item?.sub ?? ""
                    font.pixelSize: 12
                    color: Theme.text3
                }
            }
            Row {
                id: tail
                x: parent.width - width - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Repeater {
                        model: Math.min(4, result.running)
                        delegate: Rectangle {
                            width: 5
                            height: 5
                            rotation: 45
                            antialiasing: true
                            color: Theme.accent
                        }
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.plate.armed !== "" && root.plate.armed === result.item?.id ? I18n.t("confirm") : I18n.t("lnKind_" + (result.item?.kind ?? "app"))
                    font.pixelSize: 11
                    color: root.plate.armed !== "" && root.plate.armed === result.item?.id ? Theme.warning : Theme.text3
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: (root.line?.n ?? 99) <= 9
                    width: 20
                    height: 20
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.alpha(Theme.khaki, root.current ? 0.8 : 0.3)
                    Txt {
                        anchors.centerIn: parent
                        text: String(root.line?.n ?? "")
                        mono: true
                        font.pixelSize: 11
                        color: root.current ? Theme.select : Theme.text3
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onPositionChanged: mouse => root.plate.point(root.at, 0, mapToItem(null, mouse.x, mouse.y))
                onClicked: mouse => root.plate.press(root.at, 0, mouse.button)
            }
        }
    }
}

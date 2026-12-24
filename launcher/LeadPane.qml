pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The picked thing in full, at the right of the launcher: a game's art under
// its logo, or a program's icon in a turning medallion; what it is; and what
// can be done with it (Tab goes there).
Item {
    id: root

    property var item: null
    property var plate: null
    readonly property var steps: root.plate?.steps ?? []
    readonly property bool wide: root.item?.kind === "game" && String(root.item?.wide ?? "") !== ""
    readonly property string itemId: root.item?.id ?? ""

    onItemIdChanged: {
        if (Theme.k > 0)
            enter.restart();
    }
    ParallelAnimation {
        id: enter
        NumberAnimation {
            target: body
            property: "opacity"
            from: 0
            to: 1
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: body
            property: "x"
            from: 14
            to: 0
            duration: Theme.t300
            easing.type: Easing.OutCubic
        }
    }

    Rule {
        vertical: true
        height: parent.height
        color: Theme.alpha(Theme.text1, 0.22)
    }

    Item {
        id: body
        width: root.width
        height: root.height
        visible: root.item !== null

        // ── Picture
        Item {
            id: stage
            x: 22
            width: root.width - 22
            height: 178
            clip: true

            // A program's: Ryoku's sun, or a star, behind its medallion.
            Rectangle {
                visible: !root.wide && Theme.ryoku
                anchors.centerIn: parent
                width: 150
                height: 150
                radius: 75
                color: Theme.accent
                Repeater {
                    model: 9
                    delegate: Rectangle {
                        required property int index
                        y: 78 + index * 8
                        // No wider than the sun is at that height.
                        width: 2 * Math.sqrt(Math.max(0, 75 * 75 - (y - 75) * (y - 75)))
                        x: 75 - width / 2
                        height: 1 + index * 0.55
                        color: Theme.deepest
                    }
                }
            }
            Star {
                visible: !root.wide && !Theme.ryoku
                anchors.centerIn: parent
                size: 250
                stretchY: 0.75
                rotation: 4 * Math.sin(pulse.t * 0.25)
                color: Theme.alpha(Theme.accent, 0.16)
                glow: 0.30 + 0.08 * Math.sin(pulse.t * 0.9)
            }
            Loader {
                anchors.centerIn: parent
                active: !root.wide
                sourceComponent: Item {
                    implicitWidth: 116
                    implicitHeight: 116
                    Rectangle {
                        anchors.centerIn: parent
                        width: 104
                        height: 104
                        radius: 52
                        color: Theme.alpha(Theme.deepest, 0.88)
                    }
                    Sigil {
                        anchors.centerIn: parent
                        radius: 52
                        bare: true
                        lit: true
                        icon: root.itemId
                        iconSize: 1
                    }
                    AppIcon {
                        anchors.centerIn: parent
                        item: root.item
                        size: 60
                        lit: true
                    }
                }
            }

            // A game's: its hero picture, drifting slowly, fading into the plate.
            Image {
                id: hero
                visible: root.wide
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                source: root.wide ? root.item.wide : ""
                sourceSize.height: 420
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                scale: 1.08 + 0.03 * Math.sin(pulse.t * 0.21)
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.t300
                    }
                }
            }
            Rectangle {
                visible: root.wide
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop {
                        position: 0.35
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1
                        color: Theme.alpha(Theme.deepest, 0.85)
                    }
                }
            }
            Image {
                visible: root.wide && status === Image.Ready
                x: 14
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                width: parent.width * 0.56
                height: 64
                source: root.wide ? (root.item.logo ?? "") : ""
                sourceSize.width: 420
                fillMode: Image.PreserveAspectFit
                horizontalAlignment: Image.AlignLeft
                verticalAlignment: Image.AlignBottom
                asynchronous: true
            }
            Rectangle {
                visible: root.wide
                anchors.fill: parent
                color: "transparent"
                border.width: 1
                border.color: Theme.hairline
            }
            Pulse {
                id: pulse
                anchors.fill: parent
            }
        }

        // ── What it is
        Column {
            id: words
            x: 22
            y: stage.height + 14
            width: root.width - 22
            spacing: 4

            Txt {
                width: parent.width
                text: root.item?.title ?? ""
                font.pixelSize: root.item?.kind === "sum" ? 28 : 20
                weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                color: Theme.select
            }
            Txt {
                width: parent.width
                text: root.item?.about || root.item?.sub || ""
                visible: text !== ""
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: 2
                color: Theme.text2
            }
        }

        // ── What to do with it
        Column {
            x: 22
            y: words.y + words.height + 14
            width: root.width - 22
            spacing: 4

            Repeater {
                // Only as many as fit.
                model: Math.min(root.steps.length, Math.max(1, Math.floor((root.height - words.y - words.height - 14) / 38)))
                delegate: Item {
                    id: step
                    required property int index
                    readonly property var what: root.steps[step.index] ?? null
                    readonly property bool on: root.plate.inSteps && root.plate.step === step.index
                    width: parent.width
                    height: 34

                    Rectangle {
                        anchors.fill: parent
                        color: step.on ? Theme.alpha(Theme.lift, 0.95) : (over.containsMouse ? Theme.hover : Theme.alpha(Theme.raised, 0.5))
                        border.width: 1
                        border.color: step.on ? Theme.khaki : (over.containsMouse ? Theme.hoverEdge : Theme.hairline)
                    }
                    Blade {
                        x: -width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        height: parent.height * 1.3
                        lit: step.on
                    }
                    Icon {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        name: step.what?.icon ?? "chevronRight"
                        size: 15
                        color: step.on ? Theme.select : Theme.gold
                    }
                    Txt {
                        x: 38
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 38 - (step.index === 0 ? 46 : 12)
                        text: step.what?.text ?? ""
                        font.pixelSize: 13
                        color: step.on ? Theme.select : Theme.text1
                    }
                    Txt {
                        visible: step.index === 0
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Enter"
                        font.pixelSize: 11
                        color: Theme.text3
                    }
                    MouseArea {
                        id: over
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: step.what?.run()
                    }
                }
            }
        }
    }
}

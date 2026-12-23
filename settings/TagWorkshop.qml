pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The tag workshop (Settings → Identity → Tags): the tag in use, live and
// large; your tags and the templates to start from; then everything about
// the one in use: its text, shape, colours, icon, outline and glow, and
// its effects in layers, each with its own speed, strength and colour.
// Every change is saved at once (Tags.edit); the first change to the plain
// capsule makes it one of your tags.
Column {
    id: root

    property real baseDelay: 0
    readonly property var cur: Tags.current

    width: parent ? parent.width : 800
    spacing: 0

    // ── The stage: the tag as the Terminal shows it, twice the size.
    Item {
        width: root.width
        height: 136

        Rectangle {
            anchors.fill: parent
            anchors.margins: Theme.s4
            radius: Theme.rCard
            color: Theme.alpha(Theme.deepest, 0.72)
            border.width: 1
            border.color: Theme.hairline

            Txt {
                x: Theme.s4
                y: Theme.s3
                text: I18n.t("tagLive")
                font.pixelSize: 11
                font.letterSpacing: 1.2
                color: Theme.text3
            }
            Item {
                anchors.centerIn: parent
                width: stageTag.implicitWidth * 2.2
                height: stageTag.implicitHeight * 2.2

                TitleTag {
                    id: stageTag
                    design: root.cur
                    text: Profile.titleTag
                    scale: 2.2
                    transformOrigin: Item.TopLeft
                }
            }
        }
    }

    // ── Yours, and the templates.
    Column {
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        spacing: Theme.s2
        bottomPadding: Theme.s4

        Txt {
            text: I18n.t("tagMine")
            weight: Font.Medium
        }
        Flow {
            width: parent.width
            spacing: 10

            Chip {
                design: null
                chosen: !Tags.custom
                label: I18n.t("tagPlain")
                onPicked: Tags.select("")
            }
            Repeater {
                model: Tags.saved
                Chip {
                    required property var modelData
                    design: Tags.make(modelData)
                    chosen: Settings.o.tagCurrent === modelData.id
                    onPicked: Tags.select(modelData.id)
                }
            }
        }
        Txt {
            topPadding: Theme.s2
            text: I18n.t("tagTemplates")
            weight: Font.Medium
        }
        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            text: I18n.t("tagTemplatesDesc")
            font.pixelSize: Theme.fsSmall
            color: Theme.text3
        }
        Flow {
            width: parent.width
            spacing: 10

            Repeater {
                model: Tags.templates
                Chip {
                    required property var modelData
                    design: modelData
                    onPicked: Tags.addFrom(modelData)
                }
            }
        }
    }
    Rule {
        width: root.width
    }

    SettingRow {
        index: 0
        baseDelay: root.baseDelay
        label: I18n.t("tagText")
        desc: I18n.t("tagTextDesc")
        Field {
            width: 250
            text: root.cur.text
            placeholderText: Profile.titleTag
            onEditingFinished: {
                if (text !== root.cur.text)
                    Tags.edit({
                        text: text
                    });
            }
        }
    }
    SettingRow {
        index: 1
        baseDelay: root.baseDelay
        label: I18n.t("tagShape")
        desc: I18n.t("tagShapeDesc")
        Stepper {
            label: I18n.t("tagShape")
            options: Tags.shapes.map(s => ({
                        label: I18n.t("shape_" + s),
                        value: s
                    }))
            current: root.cur.shape
            onPicked: v => Tags.edit({
                    shape: v
                })
        }
    }
    SettingRow {
        index: 2
        baseDelay: root.baseDelay
        label: I18n.t("tagColors")
        desc: I18n.t("tagColorsDesc")
        Row {
            spacing: 8
            Repeater {
                model: Tags.toneNames.concat(["custom", "wallpaper"])
                ToneSwatch {
                    of: root.cur
                    required property string modelData
                    tone: modelData
                    chosen: root.cur.tone === modelData
                    onPicked: Tags.edit({
                            tone: modelData
                        })
                }
            }
        }
    }
    SettingRow {
        visible: root.cur.tone === "custom"
        index: 3
        baseDelay: root.baseDelay
        label: I18n.t("tagLeft")
        desc: I18n.t("tagLeftDesc")
        HuePick {
            value: root.cur.deep
            onPicked: hex => Tags.edit({
                    deep: hex
                })
        }
    }
    SettingRow {
        visible: root.cur.tone === "custom"
        index: 4
        baseDelay: root.baseDelay
        label: I18n.t("tagRight")
        desc: I18n.t("tagRightDesc")
        HuePick {
            value: root.cur.light
            onPicked: hex => Tags.edit({
                    light: hex
                })
        }
    }
    SettingRow {
        index: 5
        baseDelay: root.baseDelay
        label: I18n.t("tagIcon")
        desc: I18n.t("tagIconDesc")
        Column {
            spacing: 8
            Seg {
                label: I18n.t("tagIcon")
                options: ["star", "emoji", "image", "none"].map(s => ({
                            label: I18n.t("icon_" + s),
                            value: s
                        }))
                current: root.cur.icon
                onPicked: v => Tags.edit({
                        icon: v
                    })
            }
            Field {
                visible: root.cur.icon === "emoji"
                width: 120
                text: root.cur.emoji
                placeholderText: "❄"
                onEditingFinished: {
                    if (text !== root.cur.emoji)
                        Tags.edit({
                            emoji: text
                        });
                }
            }
            ImagePick {
                visible: root.cur.icon === "image"
                value: root.cur.image
                placeholder: I18n.t("tagImageHint")
                onPicked: path => Tags.edit({
                        image: path
                    })
            }
        }
    }
    SettingRow {
        index: 6
        baseDelay: root.baseDelay
        label: I18n.t("tagOutline")
        desc: I18n.t("tagOutlineDesc")
        AmountSlider {
            value: root.cur.outline
            onMoved: v => Tags.edit({
                    outline: v
                })
        }
    }
    SettingRow {
        index: 7
        baseDelay: root.baseDelay
        label: I18n.t("tagGlow")
        desc: I18n.t("tagGlowDesc")
        AmountSlider {
            value: root.cur.glow
            onMoved: v => Tags.edit({
                    glow: v
                })
        }
    }

    SettingRow {
        index: 8
        baseDelay: root.baseDelay
        label: I18n.t("tagSize")
        desc: I18n.t("tagSizeDesc")
        AmountSlider {
            from: 70
            to: 160
            step: 5
            value: root.cur.size
            onMoved: v => Tags.edit({
                    size: v
                })
        }
    }
    SettingRow {
        index: 9
        baseDelay: root.baseDelay
        label: I18n.t("tagInk")
        desc: I18n.t("tagInkDesc")
        Row {
            spacing: Theme.s3
            Btn {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("tagCaps")
                primary: root.cur.caps
                onClicked: Tags.edit({
                    caps: !root.cur.caps
                })
            }
            HuePick {
                anchors.verticalCenter: parent.verticalCenter
                value: root.cur.ink !== "" ? root.cur.ink : "#ffffff"
                onPicked: hex => Tags.edit({
                        ink: hex
                    })
            }
            Btn {
                visible: root.cur.ink !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("tagInkWhite")
                onClicked: Tags.edit({
                    ink: ""
                })
            }
        }
    }

    // ── Effects, in layers.
    Item {
        width: root.width
        height: fxHead.implicitHeight + Theme.s4

        Column {
            id: fxHead
            x: Theme.s5
            y: Theme.s3
            width: root.width - 2 * Theme.s5
            spacing: 2
            Txt {
                text: I18n.t("tagEffects")
                weight: Font.Medium
            }
            Txt {
                width: parent.width
                wrapMode: Text.WordWrap
                text: I18n.t("tagEffectsDesc")
                font.pixelSize: Theme.fsSmall
                color: Theme.text3
            }
        }
    }
    Repeater {
        model: Tags.effects

        Item {
            id: fxRow
            required property string modelData
            required property int index
            readonly property var f: root.cur.fx?.[fxRow.modelData] ?? Tags.fx(false)
            property bool picking: false

            width: root.width
            height: line.height + (fxRow.picking ? hue.height + Theme.s2 : 0) + Theme.s2

            Row {
                id: line
                x: Theme.s5
                height: 40
                spacing: Theme.s3

                Switch {
                    anchors.verticalCenter: parent.verticalCenter
                    on: fxRow.f.on
                    onToggled: Tags.editFx(fxRow.modelData, {
                        on: !fxRow.f.on
                    })
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 232
                    Txt {
                        text: I18n.t("fx_" + fxRow.modelData)
                        color: fxRow.f.on ? Theme.text1 : Theme.text2
                    }
                    Txt {
                        width: parent.width
                        elide: Text.ElideRight
                        text: I18n.t("fx_" + fxRow.modelData + "Desc")
                        font.pixelSize: 11
                        color: Theme.text3
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("tagSpeed")
                    font.pixelSize: Theme.fsSmall
                    color: Theme.text3
                }
                Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 112
                    from: 25
                    to: 300
                    step: 5
                    value: fxRow.f.speed ?? 100
                    label: I18n.t("tagSpeed")
                    muted: !fxRow.f.on
                    onMoved: v => Tags.editFx(fxRow.modelData, {
                            speed: v
                        })
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("tagAmount")
                    font.pixelSize: Theme.fsSmall
                    color: Theme.text3
                }
                Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 112
                    from: 0
                    to: 100
                    value: fxRow.f.amount ?? 70
                    label: I18n.t("tagAmount")
                    muted: !fxRow.f.on
                    onMoved: v => Tags.editFx(fxRow.modelData, {
                            amount: v
                        })
                }
                // Its colour: the tag's own unless one is chosen.
                Rectangle {
                    visible: fxRow.modelData !== "wave"
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    radius: 11
                    color: (fxRow.f.color ?? "") !== "" ? fxRow.f.color : "transparent"
                    border.width: 1
                    border.color: swatchMouse.containsMouse ? Theme.hoverEdge : Theme.hairline
                    Txt {
                        visible: (fxRow.f.color ?? "") === ""
                        anchors.centerIn: parent
                        text: "A"
                        font.pixelSize: 10
                        color: Theme.text3
                    }
                    MouseArea {
                        id: swatchMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: fxRow.picking = !fxRow.picking
                    }
                }
            }
            Row {
                id: hue
                visible: fxRow.picking
                x: Theme.s5 + 44
                y: line.height
                spacing: Theme.s3
                HuePick {
                    value: (fxRow.f.color ?? "") !== "" ? fxRow.f.color : "#9be7eb"
                    onPicked: hex => Tags.editFx(fxRow.modelData, {
                            color: hex
                        })
                }
                Btn {
                    text: I18n.t("tagColorAuto")
                    onClicked: {
                        Tags.editFx(fxRow.modelData, {
                            color: ""
                        });
                        fxRow.picking = false;
                    }
                }
            }
        }
    }

    // ── More of yours: beside the one in use, and as the ribbon.
    Column {
        x: Theme.s5
        width: root.width - 2 * Theme.s5
        topPadding: Theme.s3
        spacing: Theme.s2
        visible: Tags.saved.length > 0

        Txt {
            text: I18n.t("tagExtra")
            weight: Font.Medium
        }
        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            text: I18n.t("tagExtraDesc")
            font.pixelSize: Theme.fsSmall
            color: Theme.text3
        }
        Flow {
            width: parent.width
            spacing: 10
            Repeater {
                model: Tags.saved.filter(t => t.id !== Settings.o.tagCurrent)
                Chip {
                    required property var modelData
                    design: Tags.make(modelData)
                    chosen: (Settings.o.tagExtra ?? []).includes(modelData.id)
                    onPicked: Tags.toggleExtra(modelData.id)
                }
            }
        }
        Txt {
            topPadding: Theme.s2
            text: I18n.t("ribbonLook")
            weight: Font.Medium
        }
        Flow {
            width: parent.width
            spacing: 10
            Btn {
                text: I18n.t("frameClassic")
                primary: !Tags.ribbon
                onClicked: Settings.o.ribbonTag = ""
            }
            Repeater {
                model: Tags.saved
                Chip {
                    required property var modelData
                    design: Object.assign(Tags.make(modelData), {
                        text: Profile.ribbon
                    })
                    chosen: Settings.o.ribbonTag === modelData.id
                    onPicked: Settings.o.ribbonTag = modelData.id
                }
            }
        }
    }

    // ── Copy or remove the one in use.
    Row {
        x: Theme.s5
        topPadding: Theme.s3
        bottomPadding: Theme.s4
        spacing: Theme.s2
        visible: Tags.custom

        Btn {
            text: I18n.t("tagDuplicate")
            onClicked: Tags.addFrom(root.cur)
        }
        Btn {
            id: del
            property bool armed: false
            text: del.armed ? I18n.t("confirm") : I18n.t("tagDelete")
            primary: del.armed
            onClicked: {
                if (del.armed) {
                    Tags.remove(root.cur.id);
                    del.armed = false;
                } else {
                    del.armed = true;
                }
            }
        }
    }

    // A tag to pick: still, framed when it is the one in use.
    component Chip: Item {
        id: chip
        property var design: null
        property bool chosen: false
        property string label: ""
        signal picked

        width: tag.implicitWidth + 16
        height: tag.implicitHeight + 16

        Rectangle {
            anchors.fill: parent
            radius: Theme.rBtn
            color: "transparent"
            border.width: 2
            border.color: chip.chosen ? Theme.khaki : (chipMouse.containsMouse ? Theme.hoverEdge : "transparent")
        }
        TitleTag {
            id: tag
            anchors.centerIn: parent
            design: chip.design
            tone: Settings.o.tagTone
            text: chip.label !== "" ? chip.label : Profile.titleTag
            animate: chipMouse.containsMouse
        }
        MouseArea {
            id: chipMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: chip.picked()
        }
    }

    // A small on/off switch.
    component Switch: Item {
        id: sw2
        property bool on: false
        signal toggled

        width: 34
        height: 18

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: sw2.on ? Theme.alpha(Theme.accent, 0.55) : Theme.alpha(Theme.deepest, 0.6)
            border.width: 1
            border.color: sw2.on ? Theme.accent : Theme.hairline
            Behavior on color {
                ColorAnimation {
                    duration: Theme.t200
                }
            }
        }
        Rectangle {
            width: 12
            height: 12
            radius: 6
            y: 3
            x: sw2.on ? sw2.width - width - 3 : 3
            color: sw2.on ? "white" : Theme.text3
            Behavior on x {
                NumberAnimation {
                    duration: Theme.t200
                    easing.type: Easing.OutCubic
                }
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: sw2.toggled()
        }
    }

}

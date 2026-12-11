pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"
import "../services"

// The settings card itself: navigation, the current page and the footer.
// Opens like the game's menus: a single star blooms, then the rows rise in.
Crystal {
    id: win

    property bool open: false
    property bool fromOpen: true

    function start() {
        win.fromOpen = true;
        if (Theme.k > 0 && Settings.o.openingStar)
            bloom.restart();
    }

    readonly property var tabs: [
        {
            key: "appearance",
            icon: "appearance"
        },
        {
            key: "bar",
            icon: "layout"
        },
        {
            key: "identity",
            icon: "user"
        },
        {
            key: "sound",
            icon: "wave"
        },
        {
            key: "language",
            icon: "language"
        },
        {
            key: "motion",
            icon: "star"
        },
        {
            key: "weather",
            icon: "cloud"
        },
        {
            key: "system",
            icon: "terminal"
        }
    ]
    readonly property int tabIndex: Math.max(0, win.tabs.findIndex(t => t.key === ShellState.settingsTab))

    // A picture chosen (or kept) for the profile: arrange it first; it is
    // used only once applied. An emptied field goes back to the default.
    property string framing: ""
    property string framingPath: ""
    function arrange(kind, path) {
        const p = String(path ?? "").trim();
        if (p === "") {
            if (kind === "avatar")
                Settings.o.avatar = "";
            else
                Settings.o.banner = "";
            return;
        }
        win.framing = kind;
        win.framingPath = p;
        const current = kind === "avatar" ? Settings.o.avatar : Settings.o.banner;
        const same = p === current || (kind === "avatar" && current === "" && p === "~/.face");
        framer.open(kind, Profile.expand(p), same ? (kind === "avatar" ? Settings.o.avatarFrame : Settings.o.bannerFrame) : null);
    }
    readonly property real rowDelay: win.fromOpen ? (Settings.o.openingStar ? 320 : 80) * Theme.k : 0

    cut: 16
    tint: Theme.panel
    tintTop: Qt.rgba(0.11, 0.15, 0.19, Theme.panelAlpha)

    // Swallow clicks so they don't reach the scrim.
    MouseArea {
        anchors.fill: parent
    }

    readonly property var kanji: ({
            appearance: "外観",
            bar: "帯",
            identity: "印",
            sound: "音",
            language: "言語",
            motion: "動き",
            weather: "天気",
            system: "系"
        })

    // ── Navigation, laid out like Ryoku's QS Bar Settings: a brand plate,
    // then the pages with their kanji. The current page gets the game's
    // selection: a 2 px khaki frame, pale-yellow text, the marker outside.
    Item {
        id: nav
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 248

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: Theme.hairline
        }

        Rectangle {
            id: brand
            x: 22
            y: 24
            width: parent.width - 44
            height: 58
            color: Theme.alpha(Theme.deepest, 0.4)
            border.width: 1
            border.color: Theme.hairline

            Star {
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                size: 18
                stretchY: 1.35
                color: "#F7E3A3"
                glow: 0.6
            }
            Column {
                x: 46
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Txt {
                    text: "SPARKFROST"
                    weight: Font.DemiBold
                    font.pixelSize: 14
                    font.letterSpacing: 2.4
                }
                Txt {
                    text: I18n.t("settings").toUpperCase()
                    mono: true
                    font.pixelSize: 9
                    font.letterSpacing: 2
                    color: Theme.text3
                }
            }
        }

        Column {
            id: tabCol
            x: 22
            y: brand.y + brand.height + 24
            width: parent.width - 44
            spacing: 4

            Repeater {
                model: win.tabs

                delegate: Item {
                    id: tab
                    required property var modelData
                    required property int index
                    readonly property bool current: tab.index === win.tabIndex

                    width: tabCol.width
                    height: 38
                    activeFocusOnTab: true
                    Accessible.role: Accessible.PageTab
                    Accessible.name: I18n.t("tab_" + tab.modelData.key)
                    Accessible.selected: tab.current
                    Keys.onReturnPressed: tab.pick()
                    Keys.onSpacePressed: tab.pick()

                    function pick() {
                        win.fromOpen = false;
                        ShellState.settingsTab = tab.modelData.key;
                    }

                    Marker {
                        x: -22
                        anchors.verticalCenter: parent.verticalCenter
                        visible: tab.current
                    }
                    Rectangle {
                        anchors.fill: parent
                        color: tab.current ? Theme.alpha(Theme.lift, 0.9) : (tabMouse.containsMouse ? Theme.hover : "transparent")
                        border.width: tab.current ? 2 : (tabMouse.containsMouse || tab.activeFocus ? 1 : 0)
                        border.color: tab.current ? Theme.khaki : Theme.hoverEdge
                    }
                    Row {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: tab.modelData.icon
                            size: 16
                            color: tab.current ? Theme.select : Theme.text3
                        }
                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("tab_" + tab.modelData.key)
                            weight: Font.Medium
                            color: tab.current ? Theme.select : Theme.text1
                        }
                    }
                    Txt {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: win.kanji[tab.modelData.key] ?? ""
                        font.pixelSize: 12
                        color: tab.current ? Theme.gold : Theme.text3
                    }
                    MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: tab.pick()
                    }
                }
            }
        }

        Row {
            x: 24
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 22
            spacing: 8

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: "SF · CFG"
                mono: true
                font.pixelSize: 9
                font.letterSpacing: 1.4
                color: Theme.alpha(Theme.text1, 0.35)
            }
            Barcode {
                anchors.verticalCenter: parent.verticalCenter
                barHeight: 7
            }
        }
    }

    // Corner crosses, as on Ryoku's settings plates.
    Repeater {
        model: [[14, 14], [1, 14], [14, 1], [1, 1]]

        delegate: Item {
            id: corner
            required property var modelData
            x: corner.modelData[0] === 14 ? 14 : win.width - 23
            y: corner.modelData[1] === 14 ? 14 : win.height - 23
            width: 9
            height: 9

            Rectangle {
                x: 4
                width: 1
                height: 9
                color: Theme.alpha(Theme.text1, 0.35)
            }
            Rectangle {
                y: 4
                width: 9
                height: 1
                color: Theme.alpha(Theme.text1, 0.35)
            }
        }
    }

    // ── Page (a fresh instance per tab, so its rows replay their entrance)
    Loader {
        id: page
        anchors.left: nav.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: footer.top
        anchors.leftMargin: Theme.s8
        anchors.rightMargin: Theme.s8
        anchors.topMargin: Theme.s8
        active: win.visible
        sourceComponent: {
            switch (ShellState.settingsTab) {
            case "bar":
                return barPage;
            case "identity":
                return identityPage;
            case "sound":
                return soundPage;
            case "language":
                return languagePage;
            case "motion":
                return motionPage;
            case "weather":
                return weatherPage;
            case "system":
                return systemPage;
            }
            return appearancePage;
        }
    }

    Item {
        id: footer
        anchors.left: nav.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Theme.s8
        anchors.rightMargin: Theme.s8
        height: 72

        Txt {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("appliesNow")
            font.pixelSize: Theme.fsMeta
            color: Theme.text3
        }
        Btn {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            size: 40
            primary: true
            text: I18n.t("done")
            onClicked: ShellState.settingsOpen = false
        }
    }

    // The opening star: blooms in the centre before the rows arrive.
    Star {
        id: star
        anchors.centerIn: parent
        size: 64
        color: Theme.text1
        opacity: 0
        scale: 0.2

        ParallelAnimation {
            id: bloom
            SequentialAnimation {
                NumberAnimation {
                    target: star
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: 220 * Theme.k
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: star
                    property: "opacity"
                    to: 0
                    duration: 300 * Theme.k
                    easing.type: Easing.InCubic
                }
            }
            NumberAnimation {
                target: star
                property: "scale"
                from: 0.2
                to: 1.6
                duration: 520 * Theme.k
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
    }

    // ───────────────────────── Pages ─────────────────────────

    Component {
        id: appearancePage

        SettingsPage {
            title: I18n.t("tab_appearance")
            desc: I18n.t("appearanceDesc")
            kana: "外観"

            SettingsSection {
                number: "01"
                title: I18n.t("secSurface")
                kana: "表面"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    label: I18n.t("transparency")
                    desc: I18n.t("transparencyDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        value: Settings.o.transparency
                        unit: "%"
                        label: I18n.t("transparency")
                        onMoved: v => Settings.o.transparency = v
                    }
                }

                // Inside Ryoku the compositor blur is Ryoku's setting: hand over.
                SettingRow {
                    visible: !ShellState.standalone
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("blur")
                    desc: I18n.t("blurRyokuDesc")
                    Btn {
                        text: I18n.t("openInRyoku")
                        onClicked: {
                            ShellState.settingsOpen = false;
                            Quickshell.execDetached(["ryoku-shell", "hub", "open", "windowmanager"]);
                        }
                    }
                }

                SettingRow {
                    visible: ShellState.standalone
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("blur")
                    desc: I18n.t("blurDesc")
                    ValueSlider {
                        from: 0
                        to: 40
                        value: Settings.o.blur
                        unit: " px"
                        label: I18n.t("blur")
                        onMoved: v => Settings.o.blur = v
                    }
                }

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    label: I18n.t("frost")
                    desc: I18n.t("frostDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        value: Settings.o.frost
                        unit: "%"
                        label: I18n.t("frost")
                        onMoved: v => Settings.o.frost = v
                    }
                }

                SettingRow {
                    visible: ShellState.standalone
                    index: 4
                    baseDelay: win.rowDelay
                    label: I18n.t("hyprBlur")
                    desc: I18n.t("hyprBlurDesc")
                    OnOff {
                        current: Settings.o.hyprBlur
                        onPicked: v => Settings.o.hyprBlur = v
                    }
                }

                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    label: I18n.t("lightSweep")
                    desc: I18n.t("lightSweepDesc")
                    OnOff {
                        current: Settings.o.lightSweep
                        onPicked: v => Settings.o.lightSweep = v
                    }
                }
            }

            SettingsSection {
                number: "02"
                title: I18n.t("secColor")
                kana: "色"

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    label: I18n.t("accent")
                    desc: I18n.t("accentDesc")
                    Row {
                        spacing: Theme.s3
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 12
                            height: 12
                            radius: 6
                            color: Theme.accent
                        }
                        Stepper {
                            label: I18n.t("accent")
                            options: [
                                {
                                    label: I18n.t("acc_ice"),
                                    value: "ice"
                                },
                                {
                                    label: I18n.t("acc_wallpaper"),
                                    value: "wallpaper"
                                },
                                {
                                    label: I18n.t("acc_aurora"),
                                    value: "aurora"
                                },
                                {
                                    label: I18n.t("acc_amethyst"),
                                    value: "amethyst"
                                },
                                {
                                    label: I18n.t("acc_ember"),
                                    value: "ember"
                                },
                                {
                                    label: I18n.t("acc_custom"),
                                    value: "custom"
                                }
                            ]
                            current: Settings.o.accent
                            onPicked: v => Settings.o.accent = v
                        }
                    }
                }

                SettingRow {
                    visible: Settings.o.accent === "custom"
                    index: 4
                    baseDelay: win.rowDelay
                    label: I18n.t("accentCustom")
                    desc: I18n.t("accentCustomDesc")
                    HuePick {
                        value: Settings.o.accentCustom
                        onPicked: hex => Settings.o.accentCustom = hex
                    }
                }

                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    label: I18n.t("wallpaper")
                    desc: I18n.t("wallpaperDesc")
                    Field {
                        width: 320
                        text: Settings.o.wallpaper
                        placeholderText: "~/Imagini/wallpaper.png"
                        onEditingFinished: Settings.o.wallpaper = text.replace(/^~/, Quickshell.env("HOME"))
                    }
                }
            }

            SettingsSection {
                number: "03"
                title: I18n.t("secType")
                kana: "文字"

                SettingRow {
                    last: true
                    index: 6
                    baseDelay: win.rowDelay
                    label: I18n.t("font")
                    desc: I18n.t("fontDesc")
                    Field {
                        width: 320
                        text: Settings.o.font
                        placeholderText: "IBM Plex Sans"
                        onEditingFinished: Settings.o.font = text.trim()
                    }
                }
            }
        }
    }

    Component {
        id: barPage

        SettingsPage {
            title: I18n.t("tab_bar")
            desc: I18n.t("barDesc")
            kana: "帯"
            preview: Component {
                BarPreview {}
            }

            SettingsSection {
                number: "01"
                title: I18n.t("secForm")
                kana: "形"

                FormCards {
                    width: parent.width
                }
            }

            SettingsSection {
                number: "02"
                title: I18n.t("secFigures")
                kana: "数値"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("inBar")
                    desc: I18n.t("inBarDesc")
                    Row {
                        spacing: Theme.s2
                        Repeater {
                            model: [
                                {
                                    key: "statCpu",
                                    label: I18n.t("cpu")
                                },
                                {
                                    key: "statTemp",
                                    label: I18n.t("temp")
                                },
                                {
                                    key: "statRam",
                                    label: I18n.t("ram")
                                },
                                {
                                    key: "statGpu",
                                    label: I18n.t("gpu")
                                },
                                {
                                    key: "statNet",
                                    label: I18n.t("net")
                                }
                            ]
                            delegate: Btn {
                                required property var modelData
                                text: modelData.label
                                selected: Settings.o[modelData.key]
                                icon: Settings.o[modelData.key] ? "check" : ""
                                onClicked: Settings.o[modelData.key] = !Settings.o[modelData.key]
                            }
                        }
                    }
                }

                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    label: I18n.t("tempSensor")
                    desc: I18n.t("tempSensorDesc")
                    Seg {
                        label: I18n.t("tempSensor")
                        options: [
                            {
                                label: I18n.t("cpu"),
                                value: "cpu"
                            },
                            {
                                label: I18n.t("gpu"),
                                value: "gpu"
                            },
                            {
                                label: "NVMe",
                                value: "nvme"
                            }
                        ]
                        current: Settings.o.tempSensor
                        onPicked: v => Settings.o.tempSensor = v
                    }
                }
            }

            SettingsSection {
                number: "03"
                title: I18n.t("secClock")
                kana: "時計"

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("wsNumbers")
                    desc: I18n.t("wsNumbersDesc")
                    OnOff {
                        current: Settings.o.wsNumbers
                        onPicked: v => Settings.o.wsNumbers = v
                    }
                }

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    label: I18n.t("clockFormat")
                    desc: I18n.t("clockFormatDesc")
                    Seg {
                        label: I18n.t("clockFormat")
                        options: [
                            {
                                label: "24 h",
                                value: true
                            },
                            {
                                label: "12 h",
                                value: false
                            }
                        ]
                        current: Settings.o.clock24
                        onPicked: v => Settings.o.clock24 = v
                    }
                }

                SettingRow {
                    last: true
                    index: 4
                    baseDelay: win.rowDelay
                    label: I18n.t("seconds")
                    desc: I18n.t("secondsDesc")
                    OnOff {
                        current: Settings.o.showSeconds
                        onPicked: v => Settings.o.showSeconds = v
                    }
                }
            }
        }
    }

    Component {
        id: identityPage

        SettingsPage {
            title: I18n.t("tab_identity")
            desc: I18n.t("identityDesc")
            kana: "印"
            preview: Component {
                IdentityPreview {}
            }

            SettingsSection {
                number: "01"
                title: I18n.t("secProfile")
                kana: "印"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    label: I18n.t("profileName")
                    desc: I18n.t("profileNameDesc")
                    Field {
                        width: 250
                        text: Settings.o.profileName
                        placeholderText: Profile.name
                        onEditingFinished: Settings.o.profileName = text
                    }
                }
                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("avatar")
                    desc: I18n.t("avatarDesc")
                    Row {
                        spacing: 8

                        ImagePick {
                            value: Settings.o.avatar
                            placeholder: "~/.face"
                            onPicked: path => win.arrange("avatar", path)
                        }
                        Btn {
                            visible: Profile.avatarUrl !== ""
                            text: I18n.t("arrange")
                            onClicked: win.arrange("avatar", Settings.o.avatar !== "" ? Settings.o.avatar : "~/.face")
                        }
                    }
                }
                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    label: I18n.t("banner")
                    desc: I18n.t("bannerDesc")
                    Row {
                        spacing: 8

                        ImagePick {
                            value: Settings.o.banner
                            placeholder: I18n.t("generated")
                            onPicked: path => win.arrange("banner", path)
                        }
                        Btn {
                            visible: Settings.o.banner !== ""
                            text: I18n.t("arrange")
                            onClicked: win.arrange("banner", Settings.o.banner)
                        }
                    }
                }
                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    last: true
                    label: I18n.t("profileId")
                    desc: I18n.t("profileIdDesc")
                    Field {
                        width: 250
                        text: Settings.o.profileId
                        placeholderText: Profile.id
                        onEditingFinished: Settings.o.profileId = text
                    }
                }
            }

            SettingsSection {
                number: "02"
                title: I18n.t("secTags")
                kana: "札"

                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    label: I18n.t("titleTag")
                    desc: I18n.t("titleTagDesc")
                    Field {
                        width: 250
                        text: Settings.o.titleTag
                        placeholderText: I18n.t("defaultTag")
                        onEditingFinished: Settings.o.titleTag = text
                    }
                }
                Item {
                    width: parent.width
                    height: tones.implicitHeight + 24

                    ToneChips {
                        id: tones
                        x: 20
                        y: 6
                        current: Settings.o.tagTone
                        onPicked: tone => Settings.o.tagTone = tone
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1
                        color: Theme.hairline
                    }
                }
                SettingRow {
                    index: 5
                    baseDelay: win.rowDelay
                    last: true
                    label: I18n.t("ribbon")
                    desc: I18n.t("ribbonDesc")
                    Field {
                        width: 250
                        text: Settings.o.ribbon
                        placeholderText: I18n.t("defaultRibbon")
                        onEditingFinished: Settings.o.ribbon = text
                    }
                }
            }

            SettingsSection {
                number: "03"
                title: I18n.t("secAbout")
                kana: "紹介"

                SettingRow {
                    index: 6
                    baseDelay: win.rowDelay
                    label: I18n.t("bio")
                    desc: I18n.t("bioDesc")
                    Field {
                        width: 320
                        text: Settings.o.bio
                        placeholderText: I18n.t("noBio")
                        onEditingFinished: Settings.o.bio = text
                    }
                }
                Item {
                    width: parent.width
                    height: rowsEditor.implicitHeight + 32

                    Txt {
                        x: 20
                        y: 10
                        text: I18n.t("profileRows")
                        weight: Font.Medium
                    }
                    RowsEditor {
                        id: rowsEditor
                        x: 20
                        y: 34
                    }
                }
            }

            SettingsSection {
                number: "04"
                title: I18n.t("shortcuts")
                kana: "近道"

                Item {
                    width: parent.width
                    height: shortcutsEditor.implicitHeight + 28

                    ShortcutsEditor {
                        id: shortcutsEditor
                        x: 20
                        y: 14
                    }
                }
            }
        }
    }

    Component {
        id: soundPage

        SettingsPage {
            title: I18n.t("tab_sound")
            desc: I18n.t("soundDesc")
            kana: "音"

            SettingsSection {
                number: "01"
                title: I18n.t("secReaction")
                kana: "反応"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    label: I18n.t("reaction")
                    desc: Cava.available ? I18n.t("reactionDesc") : I18n.t("noCava")
                    Stepper {
                        label: I18n.t("reaction")
                        options: ["stardust", "wave", "constellation", "rings", "rays", "crystals", "spectrum", "off"].map(k => ({
                                    label: I18n.t("mode_" + k),
                                    value: k
                                }))
                        current: Settings.o.reaction
                        onPicked: v => Settings.o.reaction = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("ambience")
                    desc: I18n.t("ambienceDesc")
                    ValueSlider {
                        from: 0
                        to: 100
                        step: 5
                        value: Settings.o.ambience
                        unit: "%"
                        label: I18n.t("ambience")
                        onMoved: v => Settings.o.ambience = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("sensitivity")
                    desc: I18n.t("sensitivityDesc")
                    ValueSlider {
                        from: 0
                        to: 200
                        step: 5
                        value: Settings.o.sensitivity
                        unit: "%"
                        label: I18n.t("sensitivity")
                        onMoved: v => Settings.o.sensitivity = v
                    }
                }

                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    label: I18n.t("smoothing")
                    desc: I18n.t("smoothingDesc")
                    ValueSlider {
                        from: 0
                        to: 95
                        step: 5
                        value: Settings.o.smoothing
                        unit: "%"
                        label: I18n.t("smoothing")
                        onMoved: v => Settings.o.smoothing = v
                    }
                }
            }

            SettingsSection {
                number: "02"
                title: I18n.t("secEq")
                kana: "等化器"

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    label: I18n.t("equalizer")
                    desc: Eq.failed ? I18n.t("eqFailed") : I18n.t("equalizerDesc")
                    OnOff {
                        current: Settings.o.eqEnabled
                        onPicked: v => Eq.setEnabled(v)
                    }
                }
                SettingRow {
                    index: 4
                    baseDelay: win.rowDelay
                    label: I18n.t("mixer")
                    desc: I18n.t("mixerDesc")
                    Btn {
                        text: I18n.t("open")
                        icon: "equalizer"
                        onClicked: {
                            ShellState.settingsOpen = false;
                            ShellState.openSound("mix", ShellState.focusedScreen(), -1);
                        }
                    }
                }
                SettingRow {
                    last: true
                    index: 5
                    baseDelay: win.rowDelay
                    label: I18n.t("programArt") + (Object.keys(Settings.o.programArt ?? {}).length > 0 ? " · " + Object.keys(Settings.o.programArt).length : "")
                    desc: I18n.t("programArtDesc")
                    Btn {
                        visible: Object.keys(Settings.o.programArt ?? {}).length > 0
                        text: I18n.t("clearAllArt")
                        icon: "trash"
                        onClicked: Settings.o.programArt = ({})
                    }
                }
            }
        }
    }

    Component {
        id: languagePage

        SettingsPage {
            title: I18n.t("tab_language")
            desc: I18n.t("languageDesc")
            kana: "言語"

            SettingsSection {
                number: "01"
                title: I18n.t("tab_language")
                kana: "言語"

                SettingRow {
                    last: true
                    index: 0
                    baseDelay: win.rowDelay
                    label: I18n.t("interfaceLanguage")
                    desc: I18n.t("interfaceLanguageDesc")
                    Seg {
                        label: I18n.t("interfaceLanguage")
                        options: [
                            {
                                label: "Română",
                                value: "ro"
                            },
                            {
                                label: "English",
                                value: "en"
                            },
                            {
                                label: "日本語",
                                value: "ja"
                            }
                        ]
                        current: Settings.o.language
                        onPicked: v => Settings.o.language = v
                    }
                }
            }
        }
    }

    Component {
        id: motionPage

        SettingsPage {
            title: I18n.t("tab_motion")
            desc: I18n.t("motionDesc")
            kana: "動き"

            SettingsSection {
                number: "01"
                title: I18n.t("secMotion")
                kana: "動き"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    label: I18n.t("speed")
                    desc: I18n.t("speedDesc")
                    ValueSlider {
                        from: 25
                        to: 200
                        step: 5
                        value: Settings.o.animSpeed
                        unit: "%"
                        label: I18n.t("speed")
                        onMoved: v => Settings.o.animSpeed = v
                    }
                }

                SettingRow {
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("openingStar")
                    desc: I18n.t("openingStarDesc")
                    OnOff {
                        current: Settings.o.openingStar
                        onPicked: v => Settings.o.openingStar = v
                    }
                }

                SettingRow {
                    last: true
                    index: 2
                    baseDelay: win.rowDelay
                    label: I18n.t("animations")
                    desc: I18n.t("animationsDesc")
                    OnOff {
                        current: Settings.o.motion
                        onPicked: v => Settings.o.motion = v
                    }
                }
            }

            SettingsSection {
                number: "02"
                title: I18n.t("secSmooth")
                kana: "滑らか"

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    last: true
                    label: I18n.t("ambientFps")
                    desc: I18n.t("ambientFpsDesc")
                    Seg {
                        label: I18n.t("ambientFps")
                        options: [20, 30, 60].map(v => ({
                                    label: v + " fps",
                                    value: v
                                }))
                        current: Settings.o.ambientFps
                        onPicked: v => Settings.o.ambientFps = v
                    }
                }
            }
        }
    }

    Component {
        id: weatherPage

        SettingsPage {
            title: I18n.t("tab_weather")
            desc: I18n.t("weatherDesc")
            kana: "天気"

            SettingsSection {
                number: "01"
                title: I18n.t("secPlace")
                kana: "場所"

                SettingRow {
                    index: 0
                    baseDelay: win.rowDelay
                    label: I18n.t("city")
                    desc: Settings.o.city + " · " + Settings.o.latitude.toFixed(2) + ", " + Settings.o.longitude.toFixed(2)
                    Row {
                        spacing: Theme.s2
                        Field {
                            id: cityField
                            width: 220
                            placeholderText: Settings.o.city
                            onAccepted: Weather.locate(text)
                        }
                        Btn {
                            text: I18n.t("search")
                            onClicked: Weather.locate(cityField.text)
                        }
                    }
                }

                SettingRow {
                    last: true
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("units")
                    desc: I18n.t("unitsDesc")
                    Seg {
                        label: I18n.t("units")
                        options: [
                            {
                                label: "°C",
                                value: "c"
                            },
                            {
                                label: "°F",
                                value: "f"
                            }
                        ]
                        current: Settings.o.units
                        onPicked: v => Settings.o.units = v
                    }
                }
            }
        }
    }

    Component {
        id: systemPage

        SettingsPage {
            id: sys
            property bool armReset: false
            title: I18n.t("tab_system")
            desc: I18n.t("systemDesc")
            kana: "系"

            SettingsSection {
                number: "01"
                title: I18n.t("secNotifs")
                kana: "通知"

                SettingRow {
                    index: 0
                    visible: ShellState.standalone
                    baseDelay: win.rowDelay
                    label: I18n.t("notifDaemon")
                    desc: I18n.t("notifDaemonDesc")
                    OnOff {
                        current: Settings.o.notifServer
                        onPicked: v => Settings.o.notifServer = v
                    }
                }

                SettingRow {
                    last: true
                    index: 1
                    baseDelay: win.rowDelay
                    label: I18n.t("dnd")
                    desc: I18n.t("dndDesc")
                    OnOff {
                        current: Notifs.dnd
                        onPicked: v => Notifs.setDnd(v)
                    }
                }
            }

            SettingsSection {
                number: "02"
                title: I18n.t("secPresets")
                kana: "設定"

                SettingRow {
                    index: 2
                    baseDelay: win.rowDelay
                    label: I18n.t("exportPreset")
                    desc: "~/sparkfrost-preset.json"
                    Btn {
                        text: I18n.t("export")
                        onClicked: Quickshell.execDetached(["cp", Settings.path, Quickshell.env("HOME") + "/sparkfrost-preset.json"])
                    }
                }

                SettingRow {
                    index: 3
                    baseDelay: win.rowDelay
                    label: I18n.t("importPreset")
                    desc: I18n.t("importPresetDesc")
                    Row {
                        spacing: Theme.s2
                        Field {
                            id: importField
                            width: 220
                            placeholderText: "~/sparkfrost-preset.json"
                        }
                        Btn {
                            text: I18n.t("import")
                            onClicked: {
                                const p = (importField.text || "~/sparkfrost-preset.json").replace(/^~/, Quickshell.env("HOME"));
                                Quickshell.execDetached(["sh", "-c", "jq empty \"$1\" 2>/dev/null && cp \"$1\" \"$2\"", "sh", p, Settings.path]);
                            }
                        }
                    }
                }

                SettingRow {
                    last: true
                    index: 4
                    baseDelay: win.rowDelay
                    label: I18n.t("resetAll")
                    desc: I18n.t("resetAllDesc")
                    Btn {
                        text: sys.armReset ? I18n.t("confirm") : I18n.t("reset")
                        primary: sys.armReset
                        onClicked: {
                            if (sys.armReset) {
                                Settings.reset();
                                sys.armReset = false;
                            } else {
                                sys.armReset = true;
                            }
                        }
                    }
                }
            }
        }
    }

    ImageFramer {
        id: framer
        anchors.fill: parent
        z: 100
        onApplied: frame => {
            if (win.framing === "avatar") {
                Settings.o.avatar = win.framingPath;
                Settings.o.avatarFrame = frame;
            } else {
                Settings.o.banner = win.framingPath;
                Settings.o.bannerFrame = frame;
            }
        }
    }

    component OnOff: Seg {
        label: ""
        options: [
            {
                label: I18n.t("on"),
                value: true
            },
            {
                label: I18n.t("off"),
                value: false
            }
        ]
    }

    component ValueSlider: Row {
        id: vs
        property real from: 0
        property real to: 100
        property real step: 1
        property real value: 0
        property string unit: ""
        property string label: ""
        signal moved(real value)

        spacing: Theme.s4

        Slider {
            anchors.verticalCenter: parent.verticalCenter
            width: 264
            from: vs.from
            to: vs.to
            step: vs.step
            value: vs.value
            label: vs.label
            onMoved: v => vs.moved(v)
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: 56
            horizontalAlignment: Text.AlignRight
            text: Math.round(vs.value) + vs.unit
            mono: true
            color: Theme.text2
        }
    }
}

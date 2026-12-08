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
    readonly property real rowDelay: win.fromOpen ? (Settings.o.openingStar ? 320 : 80) * Theme.k : 0

    cut: 16
    tint: Theme.panel
    tintTop: Qt.rgba(0.11, 0.15, 0.19, Theme.panelAlpha)

    // Swallow clicks so they don't reach the scrim.
    MouseArea {
        anchors.fill: parent
    }

    // ── Navigation
    Rectangle {
        id: nav
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 1
        width: 240
        radius: 0
        color: "transparent"

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: Theme.hairline
        }

        Column {
            anchors.fill: parent
            anchors.margins: Theme.s3
            anchors.topMargin: Theme.s6
            spacing: Theme.s6

            Txt {
                leftPadding: Theme.s3
                text: I18n.t("settings")
                weight: Font.Medium
                font.pixelSize: Theme.fsTitle + 1
            }

            Item {
                width: parent.width
                height: tabCol.implicitHeight

                // The signature marks the active tab and slides to the next one.
                Star {
                    x: -Theme.s3 + 2
                    y: win.tabIndex * 40 + 2
                    size: 8
                    stretchY: 4
                    color: Theme.accent

                    Behavior on y {
                        NumberAnimation {
                            duration: Theme.enter
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curve
                        }
                    }
                }

                Column {
                    id: tabCol
                    width: parent.width
                    spacing: Theme.s1

                    Repeater {
                        model: win.tabs

                        delegate: Rectangle {
                            id: tab
                            required property var modelData
                            required property int index
                            readonly property bool current: tab.index === win.tabIndex

                            width: tabCol.width
                            height: 36
                            radius: Theme.rBtn
                            color: tab.current ? Theme.alpha(Theme.text1, 0.08) : (tabMouse.containsMouse ? Theme.hover : "transparent")
                            border.width: tab.activeFocus ? 2 : 0
                            border.color: Theme.accent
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

                            Behavior on color {
                                ColorAnimation {
                                    duration: Theme.fast
                                }
                            }

                            Rectangle {
                                visible: tab.current
                                x: tab.radius
                                y: 1
                                width: parent.width - 2 * tab.radius
                                height: 1
                                color: Theme.highlight
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: Theme.s3
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: Theme.s3

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: tab.modelData.icon
                                    color: tab.current ? Theme.text1 : Theme.text3
                                }
                                Txt {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.t("tab_" + tab.modelData.key)
                                    color: tab.current ? Theme.text1 : Theme.text2
                                }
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
                            }
                        ]
                        current: Settings.o.accent
                        onPicked: v => Settings.o.accent = v
                    }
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
                index: 5
                baseDelay: win.rowDelay
                label: I18n.t("lightSweep")
                desc: I18n.t("lightSweepDesc")
                OnOff {
                    current: Settings.o.lightSweep
                    onPicked: v => Settings.o.lightSweep = v
                }
            }
            SettingRow {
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
            SettingRow {
                index: 5
                baseDelay: win.rowDelay
                last: true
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
    }

    Component {
        id: barPage

        SettingsPage {
            title: I18n.t("tab_bar")
            desc: I18n.t("barDesc")

            SettingRow {
                index: 0
                baseDelay: win.rowDelay
                label: I18n.t("barStyle")
                desc: I18n.t("barStyleDesc")
                Seg {
                    label: I18n.t("barStyle")
                    options: [
                        {
                            label: I18n.t("styleLine"),
                            value: "line"
                        },
                        {
                            label: I18n.t("styleBand"),
                            value: "band"
                        },
                        {
                            label: I18n.t("styleShards"),
                            value: "shards"
                        }
                    ]
                    current: Theme.barStyle
                    onPicked: v => Settings.o.barStyle = v
                }
            }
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
                index: 4
                baseDelay: win.rowDelay
                last: true
                label: I18n.t("seconds")
                desc: I18n.t("secondsDesc")
                OnOff {
                    current: Settings.o.showSeconds
                    onPicked: v => Settings.o.showSeconds = v
                }
            }
        }
    }

    Component {
        id: soundPage

        SettingsPage {
            title: I18n.t("tab_sound")
            desc: I18n.t("soundDesc")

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
            SettingRow {
                index: 3
                baseDelay: win.rowDelay
                last: true
                label: I18n.t("equalizer")
                desc: Eq.failed ? I18n.t("eqFailed") : I18n.t("equalizerDesc")
                OnOff {
                    current: Settings.o.eqEnabled
                    onPicked: v => Eq.setEnabled(v)
                }
            }
        }
    }

    Component {
        id: languagePage

        SettingsPage {
            title: I18n.t("tab_language")
            desc: I18n.t("languageDesc")

            SettingRow {
                index: 0
                baseDelay: win.rowDelay
                last: true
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

    Component {
        id: motionPage

        SettingsPage {
            title: I18n.t("tab_motion")
            desc: I18n.t("motionDesc")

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
                index: 2
                baseDelay: win.rowDelay
                last: true
                label: I18n.t("animations")
                desc: I18n.t("animationsDesc")
                OnOff {
                    current: Settings.o.motion
                    onPicked: v => Settings.o.motion = v
                }
            }
        }
    }

    Component {
        id: weatherPage

        SettingsPage {
            title: I18n.t("tab_weather")
            desc: I18n.t("weatherDesc")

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
                index: 1
                baseDelay: win.rowDelay
                last: true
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

    Component {
        id: systemPage

        SettingsPage {
            id: sys
            property bool armReset: false

            title: I18n.t("tab_system")
            desc: I18n.t("systemDesc")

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
                index: 1
                baseDelay: win.rowDelay
                label: I18n.t("dnd")
                desc: I18n.t("dndDesc")
                OnOff {
                    current: Notifs.dnd
                    onPicked: v => Notifs.setDnd(v)
                }
            }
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
                index: 4
                baseDelay: win.rowDelay
                last: true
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

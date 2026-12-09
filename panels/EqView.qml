pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"
import "../services"
import "../services/EqPresets.js" as Presets

// The equalizer page of the sound panel, laid out as a menu in the game: on
// the left the picture of what is running (the game, else the music), on the
// right the response as a gold curve through the ten bands, which morphs when
// a preset is picked, the ten bands as star sliders (double-click returns one
// to zero) and the presets: music, games (the one that suits the game in
// front is marked, never applied by itself) and, last, your own.
Item {
    id: root

    readonly property bool on: Settings.o.eqEnabled
    readonly property bool wide: root.width >= 700
    readonly property real artWidth: root.wide ? Math.round(root.width * 0.41) : 0

    implicitHeight: col.implicitHeight

    // Programs making sound are looked at for a game while this page shows.
    readonly property bool live: ShellState.openPanel === "media"
    onLiveChanged: Mixer.use(root.live)
    Component.onCompleted: {
        if (root.live)
            Mixer.use(true);
    }
    Component.onDestruction: {
        if (root.live)
            Mixer.use(false);
    }

    // The curve morphs from what it showed to the new gains.
    property var fromG: Array.from(Settings.o.eqGains)
    property var toG: Array.from(Settings.o.eqGains)
    property real mixT: 1
    readonly property var shownG: {
        const out = [];
        for (let i = 0; i < 10; i++) {
            const a = root.fromG[i] ?? 0, b = root.toG[i] ?? 0;
            out.push(a + (b - a) * root.mixT);
        }
        return out;
    }

    Connections {
        target: Settings.o
        function onEqGainsChanged() {
            root.fromG = root.shownG.slice();
            root.toG = Array.from(Settings.o.eqGains);
            if (Theme.k > 0)
                morph.restart();
            else
                root.mixT = 1;
        }
    }
    NumberAnimation {
        id: morph
        target: root
        property: "mixT"
        from: 0
        to: 1
        duration: Math.max(1, Theme.t500)
        easing.type: Easing.OutCubic
    }

    ArtPane {
        visible: root.wide
        width: root.artWidth
        height: col.implicitHeight
    }

    Column {
        id: col
        x: root.wide ? root.artWidth + 24 : 0
        width: root.width - x
        spacing: 12

        // ── State
        Reveal {
            width: col.width
            order: 0

            Item {
                width: col.width
                height: 40

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - power.width - 16
                    spacing: 2

                    Txt {
                        text: I18n.t("equalizer")
                        font.pixelSize: 14
                        weight: Font.DemiBold
                        color: root.on ? Theme.select : Theme.text1
                    }
                    Txt {
                        width: parent.width
                        text: root.on ? I18n.t("eqOnSystem") : I18n.t("eqOffNote")
                        font.pixelSize: 11
                        color: Theme.text3
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                    Txt {
                        visible: Eq.preampDb < 0
                        width: parent.width
                        text: I18n.t("headroom") + " " + Eq.preampDb.toFixed(1).replace("-", "−") + " dB"
                        mono: true
                        font.pixelSize: 10
                        color: Theme.gold
                    }
                }
                Pill {
                    id: power
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "bolt"
                    iconColor: root.on ? Theme.select : Theme.gold
                    value: root.on ? I18n.t("on") : I18n.t("off")
                    active: root.on
                    label: I18n.t("equalizer")
                    onClicked: {
                        if (!root.on) {
                            powerSpark.burst();
                            curveSheen.play();
                        }
                        Eq.setEnabled(!root.on);
                    }

                    Sparks {
                        id: powerSpark
                        x: 12
                        y: power.height / 2
                        spread: 18
                    }
                }
            }
        }

        Txt {
            visible: Eq.failed
            width: col.width
            wrapMode: Text.Wrap
            text: I18n.t("eqFailed")
            color: Theme.badge
            font.pixelSize: 12
        }

        // ── The curve
        Reveal {
            width: col.width
            order: 1

            Item {
                id: curveBox
                width: col.width
                height: 86
                opacity: root.on ? 1 : 0.5

                Behavior on opacity {
                    OpacityAnimator {
                        duration: Theme.t300
                    }
                }

                readonly property real zeroY: height / 2
                function px(i) {
                    return (i + 0.5) * width / 10;
                }
                function py(g) {
                    return curveBox.zeroY - g / 12 * (curveBox.height / 2 - 6);
                }
                readonly property string line: {
                    const g = root.shownG;
                    const pts = [];
                    for (let i = 0; i < 10; i++)
                        pts.push([curveBox.px(i), curveBox.py(g[i] ?? 0)]);
                    let d = `M 0 ${pts[0][1]} L ${pts[0][0]} ${pts[0][1]}`;
                    for (let i = 0; i < 9; i++) {
                        const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(9, i + 2)];
                        const c1x = p1[0] + (p2[0] - p0[0]) / 6, c1y = p1[1] + (p2[1] - p0[1]) / 6;
                        const c2x = p2[0] - (p3[0] - p1[0]) / 6, c2y = p2[1] - (p3[1] - p1[1]) / 6;
                        d += ` C ${c1x} ${c1y} ${c2x} ${c2y} ${p2[0]} ${p2[1]}`;
                    }
                    d += ` L ${curveBox.width} ${pts[9][1]}`;
                    return d;
                }

                // Zero line and the ±6 dB guides.
                Rectangle {
                    y: curveBox.zeroY
                    width: parent.width
                    height: 1
                    color: Theme.alpha(Theme.gold, 0.35)
                }
                Repeater {
                    model: [6, -6]

                    delegate: Rectangle {
                        required property var modelData
                        y: Math.round(curveBox.py(modelData))
                        width: curveBox.width
                        height: 1
                        color: Theme.alpha(Theme.text1, 0.07)
                    }
                }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeColor: "transparent"
                        fillColor: Theme.alpha(Theme.gold, 0.12)
                        PathSvg {
                            path: curveBox.line + ` L ${curveBox.width} ${curveBox.zeroY} L 0 ${curveBox.zeroY} Z`
                        }
                    }
                    ShapePath {
                        strokeColor: Theme.gold
                        strokeWidth: 1.6
                        fillColor: "transparent"
                        capStyle: ShapePath.RoundCap
                        joinStyle: ShapePath.RoundJoin
                        PathSvg {
                            path: curveBox.line
                        }
                    }
                }

                // A diamond on each band; the one in hand lights and grows.
                Repeater {
                    model: 10

                    delegate: Rectangle {
                        id: knot
                        required property int index
                        readonly property bool hot: bands.count > knot.index && (bands.itemAt(knot.index)?.hot ?? false)
                        x: curveBox.px(knot.index) - width / 2
                        y: curveBox.py(root.shownG[knot.index] ?? 0) - height / 2
                        width: 7
                        height: 7
                        rotation: 45
                        antialiasing: true
                        color: knot.hot ? Theme.select : Theme.gold
                        scale: knot.hot ? 1.6 : 1

                        Behavior on scale {
                            ScaleAnimator {
                                duration: Theme.t200
                                easing.type: Easing.OutBack
                            }
                        }
                    }
                }

                Sheen {
                    id: curveSheen
                    color: Qt.rgba(1, 0.95, 0.75, 0.18)
                }
            }
        }

        // ── The bands
        Reveal {
            width: col.width
            order: 2

            Row {
                width: col.width

                Repeater {
                    id: bands
                    model: 10

                    delegate: Column {
                        id: band
                        required property int index
                        readonly property bool hot: slider.hot
                        width: col.width / 10
                        spacing: 6

                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: {
                                const g = Settings.o.eqGains[band.index] ?? 0;
                                return (g > 0 ? "+" : "") + g;
                            }
                            mono: true
                            font.pixelSize: 10
                            color: band.hot ? Theme.select : Theme.text3
                        }
                        VSlider {
                            id: slider
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 112
                            dim: !root.on
                            label: I18n.t("band") + " " + (band.index + 1)
                            value: Settings.o.eqGains[band.index] ?? 0
                            onMoved: v => Eq.setGain(band.index, v)
                        }
                        Txt {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: {
                                const f = Settings.eqFrequencies[band.index];
                                return f >= 1000 ? (f / 1000) + "k" : String(f);
                            }
                            mono: true
                            font.pixelSize: 10
                            color: band.hot ? Theme.select : Theme.text2
                        }
                    }
                }
            }
        }


        // ── Presets: music, games, then yours.
        SectionLabel {
            width: col.width
            text: I18n.t("presetsMusic")
            order: 3
        }
        Reveal {
            width: col.width
            order: 4

            Flow {
                width: col.width
                spacing: 7

                Repeater {
                    model: Presets.inGroup("music")

                    delegate: PresetPill {
                        required property var modelData
                        key: modelData.key
                    }
                }
            }
        }
        SectionLabel {
            width: col.width
            text: I18n.t("presetsGames")
            order: 5
        }
        Reveal {
            width: col.width
            order: 6

            Flow {
                width: col.width
                spacing: 7

                Repeater {
                    model: Presets.inGroup("game")

                    delegate: PresetPill {
                        required property var modelData
                        key: modelData.key
                    }
                }
            }
        }
        Reveal {
            width: col.width
            order: 7

            Row {
                spacing: 10

                PresetPill {
                    key: "custom"
                    icon: "sliders"
                }
                Txt {
                    visible: Settings.o.eqPreset === "custom"
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("resetCustom")
                    font.pixelSize: 12
                    color: resetMouse.containsMouse ? Theme.select : Theme.gold

                    MouseArea {
                        id: resetMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Eq.resetCustom()
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: Settings.o.eqPreset !== "custom"
                    text: I18n.t("customHint")
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }
        }
    }

    // A preset as a pill; the one that suits the game in front carries a
    // star.
    component PresetPill: Pill {
        id: pp

        property string key: ""
        readonly property bool suggested: pp.key === Games.genre && Games.present

        pad: 11
        icon: pp.suggested ? "star" : ""
        iconColor: Theme.select
        value: I18n.t("eq_" + pp.key)
        active: Settings.o.eqPreset === pp.key
        label: pp.suggested ? value + " · " + I18n.t("recommended") : value
        onClicked: Eq.applyPreset(pp.key)
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../common"
import "../services"

// The equalizer page of the sound panel: the response drawn as a gold
// curve through the ten bands, which morphs when a preset is picked; under
// it the ten bands as star sliders (double-click returns one to zero), and
// the presets as pills. Turning it on throws a spark and a gleam.
Column {
    id: root

    spacing: 12

    readonly property bool on: Settings.o.eqEnabled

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

    // ── State
    Reveal {
        width: root.width
        order: 0

        Item {
            width: root.width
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
        width: root.width
        wrapMode: Text.Wrap
        text: I18n.t("eqFailed")
        color: Theme.badge
        font.pixelSize: 12
    }

    // ── The curve
    Reveal {
        width: root.width
        order: 1

        Item {
            id: curveBox
            width: root.width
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
        width: root.width
        order: 2

        Row {
            width: root.width

            Repeater {
                id: bands
                model: 10

                delegate: Column {
                    id: band
                    required property int index
                    readonly property bool hot: slider.hot
                    width: root.width / 10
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

    // ── Presets
    SectionLabel {
        width: root.width
        text: I18n.t("presets")
        order: 3
    }
    Reveal {
        width: root.width
        order: 4

        Flow {
            width: root.width
            spacing: 8

            Repeater {
                model: ["flat", "bass", "treble", "vocal", "pop", "rock", "jazz", "classic"]

                delegate: Pill {
                    required property string modelData
                    pad: 12
                    value: I18n.t("eq_" + modelData)
                    active: Settings.o.eqPreset === modelData
                    label: value
                    onClicked: Eq.applyPreset(modelData)
                }
            }
        }
    }
}

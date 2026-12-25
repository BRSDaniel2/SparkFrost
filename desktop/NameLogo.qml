pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Your name as the edition's own logo, for a moment after you come in: under
// a star on a line of sound, its letters gathering from both sides; or across
// a cut sun, on a stroke of ink.
Item {
    id: root

    property real k: 1
    // Seconds since it came, and when it is to be gone.
    property real at: 0
    property real until: 2.8
    readonly property string name: (Settings.o.profileName !== "" ? Settings.o.profileName : Quickshell.env("USER") ?? "").slice(0, 24)
    readonly property real gone: root.over(root.until - 0.55, 0.55)

    // 0..1 from `from` on for `lasts` seconds, slowing down.
    function over(from, lasts) {
        const x = Math.max(0, Math.min(1, (root.at - from) / lasts));
        return 1 - Math.pow(1 - x, 3);
    }

    readonly property real sun: 118
    height: 300 * root.k

    Item {
        id: body
        anchors.centerIn: parent
        width: root.width / root.k
        height: 300
        scale: root.k
        opacity: root.over(0, 0.35) * (1 - root.gone)

        // What the words stand on, over any desktop.
        Rectangle {
            id: band
            readonly property real wide: Math.min(body.width, letters.width + 760)
            readonly property color ground: Theme.ryoku ? "#0b0807" : Theme.deepest
            anchors.centerIn: parent
            width: band.wide * root.over(0, 0.6)
            height: 210
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: Theme.alpha(band.ground, 0)
                }
                GradientStop {
                    position: 0.1
                    color: Theme.alpha(band.ground, 0.1)
                }
                GradientStop {
                    position: 0.2
                    color: Theme.alpha(band.ground, 0.38)
                }
                GradientStop {
                    position: 0.32
                    color: Theme.alpha(band.ground, 0.74)
                }
                GradientStop {
                    position: 0.42
                    color: Theme.alpha(band.ground, 0.88)
                }
                GradientStop {
                    position: 0.58
                    color: Theme.alpha(band.ground, 0.88)
                }
                GradientStop {
                    position: 0.68
                    color: Theme.alpha(band.ground, 0.74)
                }
                GradientStop {
                    position: 0.8
                    color: Theme.alpha(band.ground, 0.38)
                }
                GradientStop {
                    position: 0.9
                    color: Theme.alpha(band.ground, 0.1)
                }
                GradientStop {
                    position: 1
                    color: Theme.alpha(band.ground, 0)
                }
            }
        }
        // Its two edges, running out from the middle.
        Repeater {
            model: 2
            delegate: Rectangle {
                id: edge
                required property int index
                anchors.horizontalCenter: parent.horizontalCenter
                y: edge.index === 0 ? band.y : band.y + band.height - 1
                width: band.wide * root.over(0.1, 0.8)
                height: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop {
                        position: 0
                        color: Theme.alpha(Theme.gold, 0)
                    }
                    GradientStop {
                        position: 0.5
                        color: Theme.ryoku ? Theme.accent : Theme.gold
                    }
                    GradientStop {
                        position: 1
                        color: Theme.alpha(Theme.gold, 0)
                    }
                }
            }
        }

        // ── The mark: a star with its orbits, or the cut sun
        Item {
            id: mark
            visible: !Theme.ryoku
            x: body.width / 2
            y: band.y
            scale: 0.4 + 0.6 * root.over(0.05, 0.7)
            Repeater {
                model: 2
                delegate: Rectangle {
                    id: orbit
                    required property int index
                    readonly property real r: 38 + orbit.index * 11
                    x: -orbit.r
                    y: -orbit.r
                    width: 2 * orbit.r
                    height: 2 * orbit.r
                    radius: orbit.r
                    color: orbit.index === 0 ? Theme.alpha(Theme.deepest, 0.9) : "transparent"
                    border.width: 1
                    border.color: Theme.alpha(orbit.index === 0 ? Theme.gold : Theme.accent, orbit.index === 0 ? 0.9 : 0.45)
                    z: -orbit.index
                    rotation: (orbit.index === 0 ? 40 : -65) * root.at
                    Star {
                        x: orbit.width / 2 - width / 2
                        y: -height / 2
                        size: 14 - 4 * orbit.index
                        color: orbit.index === 0 ? Theme.gold : Theme.accent
                    }
                    Star {
                        x: orbit.width / 2 - width / 2
                        y: orbit.height - height / 2
                        size: 14 - 4 * orbit.index
                        color: orbit.index === 0 ? Theme.gold : Theme.accent
                    }
                }
            }
            Star {
                x: -width / 2
                y: -height / 2
                size: 62
                stretchY: 1.35
                glow: 0.9
                color: Theme.select
                rotation: 180 * (1 - root.over(0.05, 0.9))
            }
        }
        // The sun in two halves that slide home along the cut.
        Repeater {
            model: Theme.ryoku ? 2 : 0
            delegate: Item {
                id: half
                required property int index
                readonly property real slip: (half.index === 0 ? -1 : 1) * (5 + 60 * (1 - root.over(0.05, 0.6)) + 40 * root.gone)
                x: body.width / 2 + half.slip * Math.cos(-0.30)
                y: body.height / 2 + half.slip * Math.sin(-0.30)
                rotation: -0.30 * 180 / Math.PI
                opacity: root.over(0, 0.35)
                Item {
                    x: -root.sun
                    y: half.index === 0 ? -root.sun : 1.5
                    width: 2 * root.sun
                    height: root.sun - 1.5
                    clip: true
                    Rectangle {
                        y: half.index === 0 ? 0 : -root.sun - 1.5
                        width: 2 * root.sun
                        height: 2 * root.sun
                        radius: root.sun
                        color: Theme.accent
                    }
                }
            }
        }

        // ── The name
        Row {
            id: letters
            anchors.centerIn: parent
            anchors.verticalCenterOffset: Theme.ryoku ? -8 : 8
            Repeater {
                model: Array.from(Theme.ryoku ? root.name : root.name.toUpperCase())
                delegate: Item {
                    id: letter
                    required property string modelData
                    required property int index
                    // From the middle out: -1 at the first letter, 1 at the last.
                    readonly property real place: letters.children.length > 2 ? (letter.index + 0.5) / root.name.length * 2 - 1 : 0
                    readonly property real come: root.over(0.18 + 0.28 * Math.abs(letter.place), 0.6)
                    width: glyph.implicitWidth + (Theme.ryoku ? 4 : 14)
                    height: glyph.implicitHeight
                    Txt {
                        id: glyph
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: letter.modelData
                        font.pixelSize: Theme.ryoku ? 84 : 64
                        weight: Theme.ryoku ? Font.Black : Font.Light
                        color: Theme.select
                        opacity: letter.come
                        transform: Translate {
                            x: letter.place * (90 * (1 - letter.come) + 70 * root.gone)
                            y: Theme.ryoku ? -26 * (1 - letter.come) : 0
                        }
                    }
                }
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: band.y + band.height - 46
            text: Theme.ryoku ? "おかえりなさい" : I18n.t("welcomeBack")
            font.pixelSize: 17
            font.letterSpacing: 5
            color: Theme.ryoku ? Theme.select : Theme.gold
            opacity: root.over(0.6, 0.6)
        }
        // Stars on both sides of the name; in ink, two short strokes.
        Repeater {
            model: 2
            delegate: Item {
                id: wing
                required property int index
                readonly property int way: wing.index === 0 ? -1 : 1
                x: body.width / 2 + wing.way * (letters.width / 2 + 34 + 26 * root.over(0.3, 0.8))
                y: letters.y + letters.height / 2
                opacity: root.over(0.4, 0.5)
                Rectangle {
                    x: wing.way > 0 ? 14 : -14 - width
                    width: 120 * root.over(0.4, 0.8)
                    height: Theme.ryoku ? 3 : 1
                    color: Theme.alpha(Theme.ryoku ? Theme.accent : Theme.gold, 0.8)
                }
                Star {
                    x: -width / 2
                    y: -height / 2
                    size: 20
                    glow: 0.5
                    color: Theme.accent
                }
            }
        }
    }
}

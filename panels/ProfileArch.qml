import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "../common"
import "../services"

// The portrait arch of the game's profile: a tall arch holding the banner
// (or, without one, a living night sky with a beam of light), two thin
// concentric frame lines, and the avatar in a gold-ringed circle over its foot.
// The banner and the avatar can be GIFs or animated WebPs; they move, and
// they sit as arranged in Settings (a point at the middle and a zoom).
Item {
    id: root

    property string bannerUrl: Profile.bannerUrl
    property string avatarUrl: Profile.avatarUrl
    property var bannerFrame: Profile.bannerFrame
    property var avatarFrame: Profile.avatarFrame
    property string name: Profile.name
    // A GIF or an animated WebP banner or avatar moves while this is true
    // (the menu or the settings showing it is open).
    property bool play: true

    implicitWidth: 164
    implicitHeight: 214

    function archPath(x, y, w, h, foot) {
        const r = w / 2;
        return `M ${x} ${y + r} A ${r} ${r} 0 0 1 ${x + w} ${y + r} L ${x + w} ${y + h - foot} Q ${x + w} ${y + h} ${x + w - foot} ${y + h} L ${x + foot} ${y + h} Q ${x} ${y + h} ${x} ${y + h - foot} Z`;
    }

    // Outer frame lines
    Shape {
        anchors.fill: parent
        anchors.margins: -10
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.gold, 0.42)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: root.archPath(4, 4, root.width + 12, root.height + 12, 14)
            }
        }
        ShapePath {
            strokeColor: Theme.alpha(Theme.gold, 0.18)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: root.archPath(0, 0, root.width + 20, root.height + 20, 18)
            }
        }
    }

    // The arch shape, used as a mask.
    Shape {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: "white"
            PathSvg {
                path: root.archPath(0, 0, root.width, root.height, 12)
            }
        }
    }

    // Drawn through the arch as a layer, so a moving banner keeps moving.
    Item {
        id: art
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "#0E2C3A"
                }
                GradientStop {
                    position: 0.65
                    color: "#0A1A24"
                }
                GradientStop {
                    position: 1
                    color: "#061114"
                }
            }
        }
        Ambience {
            visible: root.bannerUrl === ""
            anchors.fill: parent
            mode: "stardust"
            seed: 41
        }
        // A beam of light down the middle of the sky.
        Rectangle {
            visible: root.bannerUrl === ""
            anchors.horizontalCenter: parent.horizontalCenter
            width: 26
            height: parent.height
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Qt.rgba(0.78, 0.95, 1, 0.22)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }
        }
        FramedArt {
            anchors.fill: parent
            visible: root.bannerUrl !== ""
            source: root.bannerUrl
            frame: root.bannerFrame
            play: root.play && root.visible
        }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.text1, 0.55)
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: root.archPath(0.5, 0.5, root.width - 1, root.height - 1, 12)
            }
        }
    }

    // Avatar
    Item {
        id: avatar
        width: 92
        height: 92
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height - height + 22

        Rectangle {
            id: circle
            anchors.fill: parent
            radius: width / 2
            visible: false
            layer.enabled: true
            color: "white"
        }
        Item {
            id: face
            anchors.fill: parent
            layer.enabled: true
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: circle
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: "#2B5566"
                    }
                    GradientStop {
                        position: 1
                        color: "#101820"
                    }
                }
            }
            Txt {
                anchors.centerIn: parent
                visible: root.avatarUrl === ""
                text: (root.name || "?").charAt(0).toUpperCase()
                font.pixelSize: 40
                weight: Font.DemiBold
                color: Theme.text1
            }
            FramedArt {
                anchors.fill: parent
                visible: root.avatarUrl !== ""
                source: root.avatarUrl
                frame: root.avatarFrame
                play: root.play && root.visible
            }
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -3
            radius: width / 2
            color: "transparent"
            border.width: 2
            border.color: Theme.warmGold
        }
        Rectangle {
            anchors.fill: parent
            anchors.margins: -8
            radius: width / 2
            color: "transparent"
            border.width: 1
            border.color: Theme.alpha(Theme.gold, 0.35)
        }
    }
}

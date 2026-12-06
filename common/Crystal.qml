import QtQuick
import QtQuick.Shapes
import QtQuick.Effects
import qs.common

// An ice plate: two cut corners, a cooler lighter top fading into the glass,
// a bright frost rim along the top edge, grain that reads as frost, and now
// and then a slow sweep of light through it. Hyprland blurs what is behind.
Item {
    id: root

    property real cut: 8
    property color tint: Theme.glass
    property color tintTop: Theme.glassTop
    property bool sweep: Settings.o.lightSweep && Theme.k > 0
    property bool frosted: true
    property bool glowEdge: false

    readonly property string outline: `M${root.cut} 0H${root.width}V${root.height - root.cut}L${root.width - root.cut} ${root.height}H0V${root.cut}Z`

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.hairlineStrong
            strokeWidth: 1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: root.height
                GradientStop {
                    position: 0
                    color: root.tintTop
                }
                GradientStop {
                    position: 0.55
                    color: root.tint
                }
                GradientStop {
                    position: 1
                    color: root.tint
                }
            }
            PathSvg {
                path: root.outline
            }
        }

        // Frost rim: the top edge catches the light, the cut corner too.
        ShapePath {
            strokeColor: Theme.rim
            strokeWidth: 1
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: `M1 ${root.cut + 1}L${root.cut + 1} 1H${root.width - 1}`
            }
        }

        // A faint line of the accent along the bottom, like light under ice.
        ShapePath {
            strokeColor: root.glowEdge ? Theme.alpha(Theme.accent, 0.55) : "transparent"
            strokeWidth: 1
            fillColor: "transparent"
            PathSvg {
                path: `M${root.width * 0.18} ${root.height - 1}H${root.width - root.cut - 2}`
            }
        }
    }

    // Opaque copy of the outline, used to clip the frost and the light sweep.
    Shape {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        ShapePath {
            fillColor: "white"
            strokeColor: "transparent"
            PathSvg {
                path: root.outline
            }
        }
    }

    Item {
        anchors.fill: parent
        visible: (root.frosted && Theme.grain > 0.005) || root.sweep
        layer.enabled: visible
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: mask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1.0
        }

        Image {
            anchors.fill: parent
            visible: root.frosted
            opacity: Theme.grain
            source: Qt.resolvedUrl("../assets/grain.png")
            fillMode: Image.Tile
            smooth: false
            asynchronous: true
        }

        Rectangle {
            id: beam
            visible: root.sweep
            width: 36
            height: root.height * 2.2
            y: -root.height * 0.6
            x: -60
            rotation: 22
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 0.5
                    color: Qt.rgba(1, 1, 1, 0.16)
                }
                GradientStop {
                    position: 1
                    color: "transparent"
                }
            }

            SequentialAnimation on x {
                running: root.sweep && root.visible
                loops: Animation.Infinite
                PauseAnimation {
                    duration: 5000 + Math.round(Math.random() * 7000)
                }
                NumberAnimation {
                    from: -60
                    to: root.width + 60
                    duration: Math.max(600, 1500 * Theme.k)
                    easing.type: Easing.InOutSine
                }
            }
        }
    }
}

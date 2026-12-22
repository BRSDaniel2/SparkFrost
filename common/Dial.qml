import QtQuick
import QtQuick.Shapes

// A small ring gauge round an icon, for the bar's figures: an open scale
// with a gap at the foot, the lit part, and a bright bead at its end. It
// redraws only when the reading changes.
Item {
    id: root

    property string icon: ""
    property real ratio: 0
    property color color: Theme.gold
    property real size: 24

    implicitWidth: root.size
    implicitHeight: root.size

    readonly property real c: root.size / 2
    readonly property real r: root.size / 2 - 2
    // Whole steps, so noise in the reading redraws nothing.
    readonly property real sweep: 280 * Math.round(Math.max(0, Math.min(1, root.ratio)) * 50) / 50

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: Theme.alpha(Theme.text1, 0.22)
            strokeWidth: 1.2
            fillColor: Theme.alpha(Theme.deepest, 0.45)
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.c
                centerY: root.c
                radiusX: root.r
                radiusY: root.r
                startAngle: 130
                sweepAngle: 280
            }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.8
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.c
                centerY: root.c
                radiusX: root.r
                radiusY: root.r
                startAngle: 130
                sweepAngle: Math.max(1, root.sweep)
            }
        }
    }
    Rectangle {
        readonly property real a: (130 + root.sweep) * Math.PI / 180
        x: root.c + root.r * Math.cos(a) - 2
        y: root.c + root.r * Math.sin(a) - 2
        width: 4
        height: 4
        radius: 2
        color: Qt.lighter(root.color, 1.35)
    }
    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: 12
        color: root.color
    }
}

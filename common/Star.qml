import QtQuick
import QtQuick.Shapes
import qs.common

// The signature: a four-point star with inward-curved flanks.
Item {
    id: root

    property color color: Theme.accent
    property real size: 8
    // Stretch along one axis, for the tall marker beside the active tab.
    property real stretchY: 1

    implicitWidth: root.size
    implicitHeight: root.size * root.stretchY

    Shape {
        width: 20
        height: 20
        anchors.centerIn: parent
        transform: Scale {
            origin.x: 10
            origin.y: 10
            xScale: root.size / 20
            yScale: root.size * root.stretchY / 20
        }
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.color
            PathSvg {
                path: "M10 0Q10 10 20 10Q10 10 10 20Q10 10 0 10Q10 10 10 0z"
            }
        }
    }
}

import QtQuick
import QtQuick.Shapes

// A banner ribbon with swallow-tail ends, dark bronze with a gold edge.
Item {
    id: root

    property string text: ""

    implicitWidth: label.implicitWidth + 56
    implicitHeight: 26

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "#C9A86A"
            strokeWidth: 1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: root.width
                y2: 0
                GradientStop {
                    position: 0
                    color: "#2A2119"
                }
                GradientStop {
                    position: 0.5
                    color: "#4A3A28"
                }
                GradientStop {
                    position: 1
                    color: "#2A2119"
                }
            }
            PathSvg {
                path: `M 0 0 L ${root.width} 0 L ${root.width - 10} ${root.height / 2} L ${root.width} ${root.height} L 0 ${root.height} L 10 ${root.height / 2} Z`
            }
        }
    }
    Rectangle {
        x: 16
        y: 4
        width: root.width - 32
        height: 1
        color: Qt.rgba(0.79, 0.66, 0.42, 0.45)
    }
    Txt {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: Theme.text1
        weight: Font.DemiBold
        font.pixelSize: 12
        font.letterSpacing: 1.2
    }
}

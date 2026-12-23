import QtQuick
import QtQuick.Shapes

// The ribbon under the portrait: swallow-tail ends, dark bronze with a gold
// edge; or, with a `design`, any tag of the workshop saying its text.
Item {
    id: root

    property string text: ""
    property var design: null

    implicitWidth: root.design ? (own.item?.implicitWidth ?? 0) : label.implicitWidth + 56
    implicitHeight: root.design ? (own.item?.implicitHeight ?? 26) : 26

    Loader {
        id: own
        active: !!root.design
        sourceComponent: TitleTag {
            design: Object.assign({}, root.design, {
                text: root.text
            })
        }
    }

    Shape {
        visible: !root.design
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
        visible: !root.design
        x: 16
        y: 4
        width: root.width - 32
        height: 1
        color: Qt.rgba(0.79, 0.66, 0.42, 0.45)
    }
    Txt {
        id: label
        visible: !root.design
        anchors.centerIn: parent
        text: root.text
        color: Theme.text1
        weight: Font.DemiBold
        font.pixelSize: 12
        font.letterSpacing: 1.2
    }
}

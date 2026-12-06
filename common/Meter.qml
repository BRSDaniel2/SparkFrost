import QtQuick
import qs.common

// A ratio against a limit. The fill carries severity (accent, warning,
// critical); the track is a lighter step of the same color.
Item {
    id: root

    property real ratio: 0
    property int level: 0
    property int thickness: 4
    readonly property color fillColor: Theme.severityColor(root.level)

    implicitWidth: 120
    implicitHeight: root.thickness
    Accessible.role: Accessible.ProgressBar

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Theme.alpha(root.fillColor, 0.18)
    }

    Rectangle {
        visible: root.ratio > 0
        width: Math.max(height, Math.min(1, root.ratio) * parent.width)
        height: parent.height
        radius: height / 2
        color: root.fillColor

        Behavior on width {
            NumberAnimation {
                duration: Theme.enter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
    }
}

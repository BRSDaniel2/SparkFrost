import QtQuick
import qs.common

// One island of the bar: frosted glass around a row of items. In strip mode
// the bar itself carries the glass and islands are transparent.
Item {
    id: root

    default property alias content: row.data
    property int padLeft: Theme.s2
    property int padRight: Theme.s2
    readonly property bool glassVisible: Settings.o.barStyle !== "strip"

    implicitWidth: row.implicitWidth + root.padLeft + root.padRight
    implicitHeight: Theme.barHeight

    Glass {
        anchors.fill: parent
        visible: root.glassVisible
        radius: Theme.rRow
    }

    Row {
        id: row
        anchors.left: parent.left
        anchors.leftMargin: root.padLeft
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.s1
    }
}

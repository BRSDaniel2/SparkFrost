pragma ComponentBehavior: Bound

import QtQuick
import qs.common

// Segmented control for a few short choices: [{ label, value }].
Rectangle {
    id: root

    property var options: []
    property var current
    property string label: ""
    property bool fill: false

    signal picked(var value)

    implicitHeight: 32
    implicitWidth: row.implicitWidth + 4
    radius: Theme.rBtn
    color: Theme.alpha(Theme.deepest, 0.6)
    border.width: 1
    border.color: Theme.hairline
    Accessible.role: Accessible.Grouping
    Accessible.name: root.label

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: root.options

            delegate: Rectangle {
                id: seg
                required property var modelData
                required property int index
                readonly property bool on: seg.modelData.value === root.current

                height: 28
                width: root.fill ? (root.width - 4 - (root.options.length - 1) * 2) / root.options.length : label.implicitWidth + 24
                radius: Theme.rCtrl
                color: seg.on ? Theme.alpha(Theme.text1, 0.12) : (mouse.containsMouse ? Theme.hover : "transparent")
                border.width: seg.activeFocus ? 2 : 0
                border.color: Theme.accent
                activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton
                Accessible.name: seg.modelData.label
                Accessible.checked: seg.on
                Keys.onReturnPressed: root.picked(seg.modelData.value)
                Keys.onSpacePressed: root.picked(seg.modelData.value)

                Behavior on color {
                    ColorAnimation {
                        duration: Theme.fast
                    }
                }

                // Hairline highlight on the selected segment
                Rectangle {
                    visible: seg.on
                    x: seg.radius
                    y: 1
                    width: parent.width - 2 * seg.radius
                    height: 1
                    color: Theme.highlight
                }

                Txt {
                    id: label
                    anchors.centerIn: parent
                    text: seg.modelData.label
                    font.pixelSize: Theme.fsMeta
                    color: seg.on ? Theme.text1 : Theme.text2
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(seg.modelData.value)
                }
            }
        }
    }
}

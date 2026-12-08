pragma ComponentBehavior: Bound

import QtQuick
import "../common"

// The six tones of the title tag, as small tags; the chosen one framed.
Row {
    id: root

    property string current: "ice"

    signal picked(string tone)

    spacing: 8

    Repeater {
        model: ["ice", "amethyst", "gold", "ember", "storm", "jade"]

        delegate: Item {
            id: chip
            required property string modelData
            width: tag.implicitWidth + 8
            height: tag.implicitHeight + 8

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "transparent"
                border.width: 2
                border.color: chip.modelData === root.current ? Theme.khaki : (mouse.containsMouse ? Theme.hoverEdge : "transparent")
            }
            TitleTag {
                id: tag
                anchors.centerIn: parent
                tone: chip.modelData
                text: I18n.t("tone_" + chip.modelData)
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.picked(chip.modelData)
            }
        }
    }
}

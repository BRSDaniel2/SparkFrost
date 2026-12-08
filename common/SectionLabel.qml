import QtQuick

// A section header: a dark strip with a small gold diamond, a muted-gold
// label and a rule that runs to the edge.
Item {
    id: root

    property string text: ""
    property string kana: ""

    implicitHeight: 22

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.strip, 0.9)
    }
    Rectangle {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 5
        height: 5
        rotation: 45
        antialiasing: true
        color: Theme.gold
    }
    Row {
        id: labels
        x: 20
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: Theme.gold
            weight: Font.Medium
            font.pixelSize: 12
            font.letterSpacing: 0.4
        }
        Txt {
            visible: root.kana !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.kana
            color: Theme.alpha(Theme.gold, 0.6)
            font.pixelSize: 11
        }
    }
    Rule {
        x: labels.x + labels.implicitWidth + 12
        width: Math.max(0, root.width - x - 8)
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.alpha(Theme.gold, 0.28)
        dotStart: false
    }
}

import QtQuick

// A title tag like the game's: a capsule in one of six tones, a small
// four-point star and the text.
Rectangle {
    id: root

    property string text: ""
    property string tone: "ice"

    readonly property var tones: ({
            ice: ["#5BE2FA", "#1E6F93"],
            amethyst: ["#C356FC", "#4E2378"],
            gold: ["#F7E3A3", "#8A6A2A"],
            ember: ["#FF9A6B", "#8C2F1F"],
            storm: ["#B79CFF", "#3D2A8C"],
            jade: ["#7BE0B5", "#1F6B53"]
        })
    readonly property var pair: root.tones[root.tone] ?? root.tones.ice

    implicitWidth: row.implicitWidth + 24
    implicitHeight: 26
    radius: height / 2
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.45)
    gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop {
            position: 0
            color: root.pair[1]
        }
        GradientStop {
            position: 0.55
            color: Qt.darker(root.pair[0], 1.25)
        }
        GradientStop {
            position: 1
            color: root.pair[0]
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Star {
            anchors.verticalCenter: parent.verticalCenter
            size: 11
            stretchY: 1.3
            color: "white"
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: "white"
            weight: Font.DemiBold
            font.pixelSize: 12
            font.letterSpacing: 0.3
            style: Text.Raised
            styleColor: Qt.rgba(0, 0, 0, 0.35)
        }
    }
}

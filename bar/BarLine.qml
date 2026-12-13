import QtQuick
import "../common"
import "../services"

// Style A, "Linia de rezonanță": no boxes. The world darkens towards the top
// edge; one hairline runs across the screen, broken by the content and ending
// in dots. Workspaces are stars on it, the clock an emblem between two
// crescents, and the sound lives on the line between the groups.
Item {
    id: bar

    property var screen: null
    readonly property real lineY: 22
    // The window title and the right group keep at least this far from the
    // clock, the same on both sides.
    readonly property real clockGap: 26

    implicitHeight: Theme.barHeight

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.deepest, Math.max(0.6, Theme.glassAlpha + 0.26))
            }
            GradientStop {
                position: 0.6
                color: Theme.alpha(Theme.deepest, Math.max(0.36, Theme.glassAlpha * 0.8))
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.deepest, 0.0)
            }
        }
    }

    StarButton {
        id: star
        x: 8
        y: bar.lineY - height / 2
        screen: bar.screen
    }
    Workspaces {
        id: ws
        x: star.x + star.width + 4
        y: bar.lineY - ws.lineY
        screen: bar.screen
        look: "stars"
    }
    WindowTitle {
        id: title
        x: ws.x + ws.width + 12
        y: bar.lineY - height / 2
        maxWidth: Math.min(Math.max(120, bar.width * 0.15), clock.x - bar.clockGap - title.x - 30)
    }

    ClockEmblem {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: 0
        width: implicitWidth
        height: bar.height
        lineY: bar.lineY
        screen: bar.screen
        look: "emblem"
    }

    Status {
        id: status
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: bar.lineY - height / 2
        screen: bar.screen
        squeeze: fit.level
    }
    Stats {
        id: stats
        anchors.right: status.left
        anchors.rightMargin: 16
        y: bar.lineY - height / 2
        screen: bar.screen
        look: "ruler"
        squeeze: fit.level
    }
    BarFit {
        id: fit
        stats: stats
        status: status
        room: bar.width - 10 - (clock.x + clock.width + bar.clockGap)
        between: 16
    }

    Gap {
        x: (title.visible ? title.x + title.width : ws.x + ws.width) + 16
        width: Math.max(0, clock.x + 6 - x)
        height: bar.height
        lineY: bar.lineY
    }
    Gap {
        x: clock.x + clock.width - 6
        width: Math.max(0, stats.x - 14 - x)
        height: bar.height
        lineY: bar.lineY
    }

    // Corner furniture
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: bar.height - 12
        spacing: 8

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: "SPARKFROST"
            mono: true
            font.pixelSize: 8
            font.letterSpacing: 1.6
            color: Theme.alpha(Theme.text1, 0.36)
        }
        Barcode {
            anchors.verticalCenter: parent.verticalCenter
            barHeight: 7
        }
    }
}

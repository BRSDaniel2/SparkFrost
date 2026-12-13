import QtQuick
import "../common"
import "../services"

// Style C, "Cioburi de cristal": the groups become angled ice shards with a
// deep teal body, a bright rim on their upper edges, facet seams and a glint
// at a vertex; the sound lives in the gaps between them.
Item {
    id: bar

    property var screen: null
    readonly property real topY: 4
    readonly property real shardH: 42
    readonly property real cy: bar.topY + bar.shardH / 2
    // The shards on both sides keep at least this far from the clock's.
    readonly property real clockGap: 22

    implicitHeight: Theme.barHeight

    // ── Left shard: the star, workspaces and the window title
    Shard {
        id: s1
        kind: "start"
        x: 6
        y: bar.topY
        width: leftRow.width + 44
        height: bar.shardH
    }
    Row {
        id: leftRow
        x: s1.x + 16
        y: bar.cy - height / 2
        spacing: 8

        StarButton {
            anchors.verticalCenter: parent.verticalCenter
            screen: bar.screen
        }
        Workspaces {
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: height / 2 - lineY
            screen: bar.screen
            look: "stars"
            compact: true
        }
        WindowTitle {
            anchors.verticalCenter: parent.verticalCenter
            // The left shard ends 28 px after the row; the title stops
            // where that would reach the clock's gap.
            maxWidth: Math.min(Math.max(120, bar.width * 0.13), s2.x - bar.clockGap - 28 - (leftRow.x + x) - 30)
        }
    }

    // ── Centre prism: time over date
    Shard {
        id: s2
        kind: "prism"
        anchors.horizontalCenter: parent.horizontalCenter
        y: bar.topY - 2
        width: clock.implicitWidth + 56
        height: bar.shardH + 4
    }
    ClockEmblem {
        id: clock
        anchors.centerIn: s2
        width: implicitWidth
        height: implicitHeight
        screen: bar.screen
        look: "stack"
    }

    // ── Right shards: usage, then status
    Shard {
        id: s4
        kind: "end"
        anchors.right: parent.right
        anchors.rightMargin: 6
        y: bar.topY
        width: status.width + 44
        height: bar.shardH
    }
    Status {
        id: status
        anchors.right: s4.right
        anchors.rightMargin: 20
        y: bar.cy - height / 2
        screen: bar.screen
        squeeze: fit.level
    }
    Shard {
        id: s3
        kind: "mid"
        anchors.right: s4.left
        anchors.rightMargin: 12
        y: bar.topY
        width: stats.width + 46
        height: bar.shardH
    }
    Stats {
        id: stats
        anchors.right: s3.right
        anchors.rightMargin: 22
        y: bar.cy - height / 2
        screen: bar.screen
        look: "bare"
        squeeze: fit.level
    }
    // Both right shards: 44 and 46 px of frame, 12 between, 6 to the edge.
    BarFit {
        id: fit
        stats: stats
        status: status
        room: bar.width - (s2.x + s2.width + bar.clockGap)
        between: 44 + 12 + 46 + 6
    }

    Gap {
        x: s1.x + s1.width + 10
        y: bar.topY
        width: Math.max(0, s2.x - 10 - x)
        height: bar.shardH
        line: false
    }
    Gap {
        x: s2.x + s2.width + 10
        y: bar.topY
        width: Math.max(0, s3.x - 10 - x)
        height: bar.shardH
        line: false
    }
}

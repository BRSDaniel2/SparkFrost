pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.common
import qs.services

// What the bar shows: islands, and the waveform or stardust in the gaps.
Item {
    id: frame

    property var screen: null
    property bool strip: false

    // Strip mode: one continuous glass band with a hairline under it.
    Glass {
        anchors.fill: parent
        visible: frame.strip
        radius: 0
        border.width: 0
        topHighlight: false

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.hairline
        }
    }

    // ── Left: workspaces and the focused window
    Island {
        id: left
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        padLeft: Theme.s1
        padRight: Theme.s3

        Workspaces {
            anchors.verticalCenter: parent.verticalCenter
            screen: frame.screen
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 16
            color: Theme.hairline
        }
        Item {
            width: Theme.s2
            height: 1
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, Math.max(80, frame.width * 0.16))
            text: ToplevelManager.activeToplevel?.title ?? ""
            color: Theme.text2
        }
    }

    // ── Centre: clock, date and the weather at a glance
    Island {
        id: centre
        // Islands spread evenly, so both gaps get the same room for the wave.
        x: Math.round(left.x + left.width + (right.x - left.x - left.width - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        padLeft: Theme.s1
        padRight: Theme.s1

        ClockChip {
            anchors.verticalCenter: parent.verticalCenter
            screen: frame.screen
        }
    }

    // ── Right: usage and status
    Row {
        id: right
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.s2

        StatsIsland {
            screen: frame.screen
        }
        StatusIsland {
            screen: frame.screen
        }
    }

    // ── The gaps: signature waveform or stardust
    Gap {
        anchors.left: left.right
        anchors.right: centre.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
    }
    Gap {
        anchors.left: centre.right
        anchors.right: right.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
    }

    component Gap: Item {
        id: gap
        readonly property bool roomy: gap.width > 72

        Waveform {
            anchors.fill: parent
            anchors.leftMargin: Theme.s4
            anchors.rightMargin: Theme.s4
            anchors.topMargin: 2
            anchors.bottomMargin: 2
            visible: gap.roomy && Settings.o.reaction === "wave"
            levels: Cava.levels
            stars: Math.max(3, Math.min(9, Math.round(width / 34)))
        }
        Dust {
            anchors.fill: parent
            anchors.leftMargin: Theme.s2
            anchors.rightMargin: Theme.s2
            visible: gap.roomy && Settings.o.reaction === "dust"
            levels: Cava.levels
            count: Math.round(width / 9)
        }
    }
}

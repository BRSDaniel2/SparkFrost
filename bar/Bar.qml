pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// The top bar on every screen: islands with the live waveform (or stardust)
// in the gaps between them.
Scope {
    id: root

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win

            required property ShellScreen modelData
            readonly property bool strip: Settings.o.barStyle === "strip"

            screen: win.modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: win.strip ? Theme.barHeight : Theme.barHeight + Theme.barMargin
            exclusiveZone: win.implicitHeight
            color: "transparent"
            WlrLayershell.namespace: "sparkfrost-bar"
            WlrLayershell.layer: WlrLayer.Top

            Component.onCompleted: ShellState.registerBar(win)
            Component.onDestruction: ShellState.unregisterBar(win)

            BarContent {
                anchors.fill: parent
                anchors.topMargin: win.strip ? 0 : Theme.barMargin
                anchors.leftMargin: win.strip ? 0 : Theme.barMargin
                anchors.rightMargin: win.strip ? 0 : Theme.barMargin
                screen: win.modelData
                strip: win.strip
            }
        }
    }
}

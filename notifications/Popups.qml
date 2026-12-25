pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"
import "../services"

// Notification popups, top right on the focused screen, under the bar.
// They step aside when the control center is open.
PanelWindow {
    id: win

    readonly property bool ccHere: ShellState.openPanel === "cc" && ShellState.panelScreen === win.screen

    screen: ShellState.focusedScreen()
    visible: Notifs.popups.length > 0 && !ShellState.settingsOpen
    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.panelGap
        right: win.ccHere ? Theme.panelGap + 420 * Theme.zoom + Theme.panelGap : Theme.panelGap
    }
    implicitWidth: 360 * Theme.zoom
    implicitHeight: Math.max(1, list.implicitHeight * Theme.zoom)
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-notifs"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: list
        width: 360
        scale: Theme.zoom
        transformOrigin: Item.TopLeft
        spacing: Theme.s2

        Repeater {
            model: Notifs.popups

            delegate: PopupCard {
                required property var modelData
                width: list.width
                notification: modelData
            }
        }
    }
}

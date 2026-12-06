pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.common
import qs.services

// Workspace numbers. The active one is bright with the signature star under
// it; used ones are secondary, empty ones muted.
Row {
    id: root

    property var screen: null
    readonly property int activeId: Hyprland.monitorFor(root.screen)?.activeWorkspace?.id ?? (Hyprland.focusedWorkspace?.id ?? 1)
    readonly property var usedIds: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id)
    readonly property int count: Math.max(6, ...root.usedIds, root.activeId)

    spacing: 0

    Repeater {
        model: root.count

        delegate: Rectangle {
            id: ws
            required property int index
            readonly property int wsId: ws.index + 1
            readonly property bool active: ws.wsId === root.activeId
            readonly property bool used: root.usedIds.includes(ws.wsId)

            width: 28
            height: 28
            radius: Theme.rCtrl
            color: ws.active ? Theme.alpha(Theme.text1, 0.08) : (mouse.containsMouse ? Theme.hover : "transparent")
            border.width: ws.activeFocus ? 2 : 0
            border.color: Theme.accent
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: I18n.t("workspace") + " " + ws.wsId
            Keys.onReturnPressed: Hypr.focusWorkspace(ws.wsId)

            Behavior on color {
                ColorAnimation {
                    duration: Theme.fast
                }
            }

            Txt {
                anchors.centerIn: parent
                text: ws.wsId
                mono: true
                color: ws.active ? Theme.text1 : (ws.used ? Theme.text2 : Theme.text3)
            }

            Star {
                visible: ws.active
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 1
                size: 6
                color: Theme.accent
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hypr.focusWorkspace(ws.wsId)
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => Hypr.cycleWorkspace(event.angleDelta.y > 0 ? -1 : 1)
    }
}

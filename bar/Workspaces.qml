pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"
import "../services"

// Workspaces. "stars": four-point stars on one thread of light; used ones
// bright, empty ones faint, the active one pale gold inside a thin orbit with
// a dot travelling round it. "tabs": numerals, the active one in a 2 px khaki
// frame with a khaki diamond under it, as on the game's tab bars.
Item {
    id: root

    property var screen: null
    property string look: "stars"
    // Where the diamond under the active tab sits, in this item's coordinates.
    property real markerY: root.height + 4

    readonly property int activeId: Hyprland.monitorFor(root.screen)?.activeWorkspace?.id ?? (Hyprland.focusedWorkspace?.id ?? 1)
    readonly property var usedIds: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id)
    readonly property int count: Math.max(6, ...root.usedIds, root.activeId)
    readonly property bool tabs: root.look === "tabs"
    readonly property int step: root.tabs ? 36 : 28
    readonly property real lineY: Settings.o.wsNumbers && !root.tabs ? root.height / 2 - 5 : root.height / 2

    implicitWidth: root.count * root.step
    implicitHeight: 36

    // The thread linking the stars
    Rectangle {
        visible: !root.tabs
        x: root.step / 2
        width: (root.count - 1) * root.step
        y: root.lineY
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.text1, 0.14)
            }
            GradientStop {
                position: Math.max(0, Math.min(1, (root.activeId - 0.5) / root.count))
                color: Theme.alpha(Theme.accent, 0.55)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.text1, 0.14)
            }
        }
    }

    Repeater {
        model: root.count

        delegate: Item {
            id: ws
            required property int index
            readonly property int wsId: ws.index + 1
            readonly property bool active: ws.wsId === root.activeId
            readonly property bool used: root.usedIds.includes(ws.wsId)

            x: ws.index * root.step
            width: root.step
            height: root.height
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: I18n.t("workspace") + " " + ws.wsId
            Keys.onReturnPressed: Hypr.focusWorkspace(ws.wsId)

            // ── Stars
            Item {
                visible: !root.tabs
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.lineY - 12
                width: 24
                height: 24

                Rectangle {
                    visible: ws.active
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: 1
                    border.color: Theme.alpha(Theme.accent, 0.6)
                }
                // A dot travelling round the orbit.
                Item {
                    visible: ws.active
                    anchors.fill: parent

                    Rectangle {
                        x: parent.width / 2 - 1.5
                        y: -1.5
                        width: 3
                        height: 3
                        radius: 1.5
                        color: Theme.accent
                    }

                    // Once round in 9 s, on the ambient clock (see
                    // AmbientClock.qml), only for the workspace in front.
                    readonly property bool turning: ws.active && root.visible && Theme.k > 0
                    onTurningChanged: AmbientClock.use(turning)
                    Component.onCompleted: if (turning)
                        AmbientClock.use(true)
                    Component.onDestruction: if (turning)
                        AmbientClock.use(false)
                    rotation: turning ? AmbientClock.t / 9 * 360 % 360 : 0
                }
                Star {
                    anchors.centerIn: parent
                    size: ws.active ? 15 : (mouse.containsMouse ? 10 : (ws.used ? 9 : 7))
                    color: ws.active ? Theme.select : Theme.alpha(Theme.text1, ws.used ? 0.92 : 0.35)
                    glow: ws.active ? 1 : 0

                    Behavior on size {
                        NumberAnimation {
                            duration: Theme.t200
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
            Txt {
                visible: !root.tabs && Settings.o.wsNumbers
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.lineY + 11
                text: ws.wsId
                font.pixelSize: 9
                weight: Font.Medium
                color: ws.active ? Theme.select : Theme.text3
            }

            // ── Tabs
            Rectangle {
                visible: root.tabs && (ws.active || mouse.containsMouse)
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 28
                color: ws.active ? Theme.alpha(Theme.lift, 0.8) : "transparent"
                border.width: ws.active ? 2 : 1
                border.color: ws.active ? Theme.khaki : Theme.hoverEdge
            }
            Txt {
                visible: root.tabs
                anchors.centerIn: parent
                text: ws.wsId
                font.pixelSize: 14
                weight: ws.active ? Font.DemiBold : Font.Medium
                color: ws.active ? Theme.select : (ws.used ? Theme.text1 : Theme.text3)
            }
            Rectangle {
                visible: root.tabs && ws.active
                anchors.horizontalCenter: parent.horizontalCenter
                y: root.markerY - 3
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.khaki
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

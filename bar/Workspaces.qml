pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Hyprland
import "../common"
import "../services"

// Workspaces as a constellation: four-point stars on one thread of light.
// Used ones are bright, empty ones faint; the active star is larger, glows
// in the accent and carries a slowly turning ring.
Item {
    id: root

    property var screen: null
    readonly property int activeId: Hyprland.monitorFor(root.screen)?.activeWorkspace?.id ?? (Hyprland.focusedWorkspace?.id ?? 1)
    readonly property var usedIds: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => w.id)
    readonly property int count: Math.max(6, ...root.usedIds, root.activeId)
    readonly property int step: 28

    implicitWidth: root.count * root.step
    implicitHeight: 36

    // The thread linking the stars
    Rectangle {
        x: root.step / 2
        width: (root.count - 1) * root.step
        y: Settings.o.wsNumbers ? 13 : 18
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.text1, 0.08)
            }
            GradientStop {
                position: Math.max(0, Math.min(1, (root.activeId - 0.5) / root.count))
                color: Theme.alpha(Theme.accent, 0.55)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.text1, 0.08)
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

            readonly property real cy: Settings.o.wsNumbers ? 13 : 18

            // Turning ring around the active star
            Shape {
                visible: ws.active
                width: 22
                height: 22
                x: (ws.width - width) / 2
                y: ws.cy - height / 2
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeColor: Theme.alpha(Theme.accent, 0.7)
                    strokeWidth: 1
                    fillColor: "transparent"
                    strokeStyle: ShapePath.DashLine
                    dashPattern: [2, 3]
                    PathSvg {
                        path: "M1 11a10 10 0 1 0 20 0a10 10 0 1 0 -20 0"
                    }
                }
                RotationAnimation on rotation {
                    running: ws.active && Theme.k > 0
                    from: 0
                    to: 360
                    duration: 14000
                    loops: Animation.Infinite
                }
            }

            // Soft halo
            Star {
                visible: ws.active
                anchors.horizontalCenter: parent.horizontalCenter
                y: ws.cy - height / 2
                size: 20
                color: Theme.alpha(Theme.accent, 0.25)
            }

            Star {
                anchors.horizontalCenter: parent.horizontalCenter
                y: ws.cy - height / 2
                size: ws.active ? 12 : (mouse.containsMouse ? 9 : 7)
                color: ws.active ? Theme.accent : (ws.used ? Theme.text1 : Theme.alpha(Theme.text1, 0.35))

                Behavior on size {
                    NumberAnimation {
                        duration: Theme.fast
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curve
                    }
                }
            }

            Txt {
                visible: Settings.o.wsNumbers
                anchors.horizontalCenter: parent.horizontalCenter
                y: 24
                text: ws.wsId
                mono: true
                font.pixelSize: 9
                color: ws.active ? Theme.text1 : Theme.text3
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: Theme.rCtrl
                color: "transparent"
                border.width: ws.activeFocus ? 2 : 0
                border.color: Theme.accent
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

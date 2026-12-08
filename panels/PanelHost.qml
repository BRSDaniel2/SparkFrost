pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// The dropdown panels of one screen: a transparent layer where only the
// panel itself takes input. A click anywhere else closes it.
PanelWindow {
    id: win

    property var targetScreen: null
    readonly property bool shown: ShellState.openPanel !== "" && ShellState.panelScreen === win.targetScreen
    property string current: ""

    onShownChanged: if (win.shown)
        win.current = ShellState.openPanel
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            if (win.shown)
                win.current = ShellState.openPanel;
        }
    }

    screen: win.targetScreen
    visible: win.shown || frame.opacity > 0.01
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Math.min((win.targetScreen?.height ?? 1080) - 64, 900)
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-panel"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: win.shown ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    mask: Region {
        item: frame
    }

    HyprlandFocusGrab {
        active: win.shown
        windows: [win, ...ShellState.barWindows]
        onCleared: ShellState.close()
    }

    readonly property var widths: ({
            "cc": 400,
            "media": 440,
            "network": 360,
            "thermals": 360,
            "storage": 400,
            "gpu": 360,
            "calendar": 760,
            "terminal": 540
        })
    readonly property int panelWidth: win.widths[win.current] ?? 380

    Crystal {
        id: frame
        cut: 12
        tint: Theme.panel
        tintTop: Qt.rgba(0.11, 0.15, 0.19, Theme.panelAlpha)

        readonly property real wantedX: {
            const w = win.panelWidth, max = win.width - w - Theme.panelGap;
            if (win.current === "cc" || ShellState.anchorX < 0)
                return win.current === "calendar" ? (win.width - w) / 2 : max;
            return Math.max(Theme.panelGap, Math.min(max, ShellState.anchorX - w / 2));
        }

        x: frame.wantedX
        y: Theme.panelGap + (win.shown ? 0 : 8)
        width: win.panelWidth
        height: Math.min(content.implicitHeight + 2 * Theme.s4, win.height - 2 * Theme.panelGap)
        opacity: win.shown ? 1 : 0
        focus: win.shown

        Keys.onEscapePressed: ShellState.close()

        Behavior on opacity {
            NumberAnimation {
                duration: win.shown ? Theme.enter : Theme.fast
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
        Behavior on y {
            NumberAnimation {
                duration: Theme.enter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }
        Behavior on x {
            enabled: win.shown && frame.opacity > 0.99
            NumberAnimation {
                duration: Theme.menu
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.curve
            }
        }

        Flickable {
            anchors.fill: parent
            anchors.margins: Theme.s4
            contentHeight: content.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height

            Loader {
                id: content
                width: parent.width
                sourceComponent: {
                    switch (win.current) {
                    case "cc":
                        return cc;
                    case "media":
                        return media;
                    case "network":
                        return network;
                    case "thermals":
                        return thermals;
                    case "storage":
                        return storage;
                    case "gpu":
                        return gpu;
                    case "calendar":
                        return calendar;
                    case "terminal":
                        return terminal;
                    }
                    return null;
                }
            }
        }
    }

    Component {
        id: cc
        ControlCenter {}
    }
    Component {
        id: media
        MediaPanel {}
    }
    Component {
        id: network
        NetworkPanel {}
    }
    Component {
        id: thermals
        ThermalsPanel {}
    }
    Component {
        id: storage
        StoragePanel {}
    }
    Component {
        id: gpu
        GpuPanel {}
    }
    Component {
        id: calendar
        CalendarPanel {}
    }
    Component {
        id: terminal
        TerminalPanel {}
    }
}

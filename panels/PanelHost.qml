pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "../common"
import "../services"

// The dropdown panels of one screen: a transparent layer where only the
// panel's plate (PanelFrame) takes input. A click anywhere else closes it.
PanelWindow {
    id: win

    property var targetScreen: null
    readonly property bool shown: ShellState.openPanel !== "" && ShellState.panelScreen === win.targetScreen
    property string current: ""

    // Every opening, and every switch to another panel, plays the plate's
    // opening (the flare, the frost growing in, the rim lights) and the
    // contents' entrance.
    onShownChanged: {
        if (win.shown) {
            win.current = ShellState.openPanel;
            frame.bloom();
            ShellState.panelEpoch++;
        } else if (win.current === "cc") {
            ShellState.notifSeen = Notifs.count;
        }
    }
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            if (!win.shown)
                return;
            if (win.current === "cc" && ShellState.openPanel !== "cc")
                ShellState.notifSeen = Notifs.count;
            win.current = ShellState.openPanel;
            frame.bloom();
            ShellState.panelEpoch++;
        }
    }
    // Dismissed notifications are not "seen" ones any more.
    Connections {
        target: Notifs
        function onCountChanged() {
            if (Notifs.count < ShellState.notifSeen)
                ShellState.notifSeen = Notifs.count;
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

    PanelFrame {
        id: frame
        current: win.current
        shown: win.shown
        areaWidth: win.width
        areaHeight: win.height
        focus: win.shown

        Keys.onEscapePressed: ShellState.close()
    }
}

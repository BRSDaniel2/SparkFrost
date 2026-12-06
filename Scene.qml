pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "common"
import "services"
import "bar"
import "panels"
import "notifications"
import "settings"

// SparkFrost as a Ryoku bar style. Ryoku's Frame loads this scene once per
// monitor and sets modelData to that monitor. Each scene draws the bar and
// the panels of its own screen; the primary screen's scene also hosts the
// notification popups and the settings window. Ryoku keeps owning
// notifications, the dock and everything else outside the bar.
PanelWindow {
    id: win

    property var modelData: null
    readonly property bool strip: Settings.o.barStyle === "strip"
    readonly property bool primary: win.modelData !== null && Quickshell.screens.length > 0 && win.modelData.name === Quickshell.screens[0].name

    screen: win.modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: win.strip ? Theme.barHeight : Theme.barHeight + Theme.barMargin
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: win.implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-bar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Component.onCompleted: {
        ShellState.registerBar(win);
        Hypr.probed;
        Sys.cpu;
        Weather.ready;
        WallAccent.ready;
    }
    Component.onDestruction: ShellState.unregisterBar(win)

    BarContent {
        anchors.fill: parent
        anchors.topMargin: win.strip ? 0 : Theme.barMargin
        anchors.leftMargin: win.strip ? 0 : Theme.barMargin
        anchors.rightMargin: win.strip ? 0 : Theme.barMargin
        screen: win.modelData
        strip: win.strip
    }

    LazyLoader {
        active: win.modelData !== null

        PanelHost {
            targetScreen: win.modelData
        }
    }

    LazyLoader {
        active: win.primary

        Popups {}
    }

    LazyLoader {
        active: win.primary

        SettingsWindow {}
    }

    // Keybinds, once for the whole desktop:
    //   qs -p ~/.config/quickshell/shell ipc call sparkfrost toggle cc
    IpcHandler {
        target: "sparkfrost"
        enabled: win.primary

        function toggle(panel: string): void {
            ShellState.toggle(panel, null, -1);
        }
        function settings(): void {
            if (ShellState.settingsOpen)
                ShellState.settingsOpen = false;
            else
                ShellState.openSettings("");
        }
        function close(): void {
            ShellState.closeAll();
        }
        function playPause(): void {
            Media.toggle();
        }
    }
}

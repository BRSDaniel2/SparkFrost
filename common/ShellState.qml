pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Which panel is open, on which screen, and under which bar item.
Singleton {
    id: root

    // "" | "cc" | "media" | "network" | "thermals" | "storage" | "gpu" | "calendar"
    property string openPanel: ""
    property var panelScreen: null
    property real anchorX: 0
    property bool settingsOpen: false
    property var settingsScreen: null
    property string settingsTab: "appearance"

    // Bar windows register here so a click on the bar does not count as
    // "outside" for the panel's focus grab.
    property var barWindows: []
    // SparkFrost normally runs as a Ryoku bar style, inside the Ryoku shell,
    // which owns notifications, the compositor settings and the audio feed.
    // shell.qml turns this on when SparkFrost runs on its own (qs -p). It
    // starts off so nothing that Ryoku owns is touched, not even for the
    // first frame.
    property bool standalone: false

    function focusedScreen() {
        const name = Hyprland.focusedMonitor?.name ?? "";
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            if (screens[i].name === name)
                return screens[i];
        }
        return screens.length > 0 ? screens[0] : null;
    }

    function toggle(name, screen, x) {
        const target = screen ?? root.focusedScreen();
        if (root.openPanel === name && root.panelScreen === target) {
            root.openPanel = "";
            return;
        }
        root.panelScreen = target;
        root.anchorX = x ?? -1;
        root.openPanel = name;
    }

    function close() {
        root.openPanel = "";
    }

    function openSettings(tab) {
        root.openPanel = "";
        if (tab)
            root.settingsTab = tab;
        root.settingsScreen = root.focusedScreen();
        root.settingsOpen = true;
    }

    function closeAll() {
        root.openPanel = "";
        root.settingsOpen = false;
    }

    function registerBar(win) {
        if (!root.barWindows.includes(win))
            root.barWindows = [...root.barWindows, win];
    }
    function unregisterBar(win) {
        root.barWindows = root.barWindows.filter(w => w !== win);
    }
}

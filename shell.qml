//@ pragma UseQApplication
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// SparkFrost: a frosted crystal shell for Hyprland, inspired by the quiet
// menus of resonance games: ice glass, starlight and sound.
// Run it with:  qs -p /path/to/sparkfrost

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services
import qs.bar
import qs.panels
import qs.notifications
import qs.settings

ShellRoot {
    id: root

    Bar {}
    Panels {}
    Popups {}
    SettingsWindow {}

    // Touch the services the bar needs from the first frame.
    Component.onCompleted: {
        Hypr.probed;
        Sys.cpu;
        Weather.ready;
        WallAccent.ready;
    }

    // Keybinds: qs -p <path> ipc call sparkfrost toggle cc
    IpcHandler {
        target: "sparkfrost"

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

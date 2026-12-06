//@ pragma UseQApplication
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// SparkFrost: a frosted crystal shell for Hyprland, inspired by the quiet
// menus of resonance games: ice glass, starlight and sound.
// Run it with:  qs -p /path/to/sparkfrost

import QtQuick
import Quickshell
import Quickshell.Io
import "common"
import "services"
import "bar"
import "panels"
import "notifications"
import "settings"

ShellRoot {
    id: root

    Bar {}
    Panels {}
    Popups {}
    SettingsWindow {}

    // Touch the services the bar needs from the first frame.
    Component.onCompleted: {
        ShellState.standalone = true;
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

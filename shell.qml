//@ pragma UseQApplication
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// SparkFrost: a frosted crystal shell for Wayland compositors (Hyprland, niri, Sway), inspired by the quiet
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
import "desktop"
import "launcher"

ShellRoot {
    id: root

    Wallpaper {}
    Bar {}
    Panels {}
    Popups {}

    LazyLoader {
        id: launcherHost
        Main {}
    }
    SettingsWindow {}

    // Touch the services the bar needs from the first frame.
    Component.onCompleted: {
        ShellState.standalone = true;
        Compositor.kind;
        Sys.cpu;
        Weather.ready;
        WallAccent.ready;
        GameMode.active;
        Hearing.on;
        Health.ok;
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
        // The app launcher.
        function launcher(): void {
            launcherHost.active = true;
            launcherHost.item.toggle("");
        }
        function close(): void {
            ShellState.closeAll();
        }
        function playPause(): void {
            Media.toggle();
        }
        // The sound panel on a page: "play", "mix" or "eq"; again closes it.
        function sound(tab: string): void {
            if (ShellState.openPanel === "media" && ShellState.soundTab === tab)
                ShellState.close();
            else
                ShellState.openSound(tab, ShellState.focusedScreen(), -1);
        }
        // Game mode: "on", "off" or "toggle".
        function game(mode: string): void {
            if (mode === "toggle")
                GameMode.toggle();
            else
                GameMode.set(mode === "on");
        }
        // The programs in the tray, as JSON: name, id, status (0 idle,
        // 1 active, 2 asks for attention), whether it has a menu, icon.
        function tray(): string {
            return JSON.stringify(Tray.items.map(i => ({
                        name: Tray.nameOf(i),
                        id: i.id,
                        status: i.status,
                        menu: i.hasMenu,
                        icon: Tray.iconOf(i).slice(0, 80)
                    })));
        }
        // Whether game mode is on now: "on" or "off".
        function gameState(): string {
            return GameMode.active ? "on" : "off";
        }
    }
}

//@ pragma UseQApplication
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

// SparkFrost: a frosted crystal shell for Wayland compositors (Hyprland, niri, Sway,
// KDE Plasma, COSMIC, labwc, Wayfire and others), inspired by the quiet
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
import "windows" as Windows
import "power" as Power
import "guide" as Guide

ShellRoot {
    id: root

    Wallpaper {}
    Welcome {}
    LyricsLine {}
    Bar {}
    Panels {}
    Popups {}
    Osd {}

    LazyLoader {
        id: launcherHost
        Main {}
    }
    // Every open window at once.
    LazyLoader {
        id: windowsHost
        Windows.Main {}
    }
    LazyLoader {
        id: powerHost
        Power.Main {}
    }
    Connections {
        target: ShellState
        function onPowerAsked(output) {
            powerHost.active = true;
            powerHost.item.toggle(output);
        }
        function onWindowsAsked(output) {
            windowsHost.active = true;
            windowsHost.item.toggle(output);
        }
    }
    SettingsWindow {}
    Guide.Main {}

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
        Load.heavy;
        Alarms.loaded;
        ShareWatch.sharing;
        Backups.ready;
        NightLight.available;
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
        // Every open window at once; again closes it.
        function windows(): void {
            ShellState.windowsAsked("");
        }
        // The power menu; again closes it.
        function power(): void {
            ShellState.powerAsked("");
        }
        // The first-run guide, again.
        function guide(): void {
            ShellState.guideOpen = !ShellState.guideOpen;
        }
        function close(): void {
            ShellState.guideOpen = false;
            ShellState.closeAll();
            windowsHost.item?.hide();
            powerHost.item?.hide();
            launcherHost.item?.hide();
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
        // Streaming mode: "on", "off" or "toggle".
        function streaming(mode: string): void {
            Privacy.set(mode === "toggle" ? !Settings.o.streaming : mode === "on");
        }
        // The end of the lock screen, to look at.
        function welcome(): void {
            ShellState.welcomeShow++;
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
        // What SparkFrost found on this computer, for a bug report. It holds
        // no names of windows, networks, files or places.
        function report(): string {
            const c = Compositor;
            return JSON.stringify({
                compositor: c.kind,
                desktop: Quickshell.env("XDG_CURRENT_DESKTOP") ?? "",
                screens: Quickshell.screens.map(s => s.width + "x" + s.height + " @" + s.devicePixelRatio),
                workspaces: c.workspaces.map(w => (w.output ? w.output + ":" : "") + w.index + (w.focused ? "*" : w.active ? "+" : "")).join(" "),
                perOutput: c.perOutput,
                blur: c.blurs ? "asked" : c.kind === "hyprland" ? "rules" : "none",
                networkManager: Net.managed,
                connected: Net.connected,
                warmLight: NightLight.bridged ? "ryoku" : NightLight.tool || "none",
                quickshellForQt: Health.builtQt,
                qt: Health.systemQt,
                healthy: Health.ok,
                safe: ShellState.safe,
                gameMode: GameMode.active
            }, null, 1);
        }
        // To the next or the previous workspace: 1 or -1.
        function workspace(step: int): void {
            Compositor.cycleWorkspace(step < 0 ? -1 : 1, ShellState.focusedScreen()?.name ?? "");
        }
        // Whether game mode is on now: "on" or "off".
        function gameState(): string {
            return GameMode.active ? "on" : "off";
        }
    }
}

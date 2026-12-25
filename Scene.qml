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
import "desktop"
import "guide" as Guide

// SparkFrost as a Ryoku bar style. Ryoku's Frame loads this scene once per
// monitor and sets modelData to that monitor. Each scene draws the bar and
// the panels of its own screen; the primary screen's scene also hosts the
// notification popups and the settings window. Ryoku keeps owning
// notifications, the dock and everything else outside the bar.
PanelWindow {
    id: win

    property var modelData: null
    readonly property bool primary: win.modelData !== null && Quickshell.screens.length > 0 && win.modelData.name === Quickshell.screens[0].name

    screen: win.modelData
    // Game mode can take the bar away (Settings → Game mode).
    visible: !(ShellState.quiet && Settings.o.gameHideBar)
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Math.round(Theme.barHeight * Theme.zoom)
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: win.implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "sparkfrost-bar"
    WlrLayershell.layer: Compositor.barLayer(win.modelData?.name ?? "")
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Component.onCompleted: {
        ShellState.registerBar(win);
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
    }
    Component.onDestruction: ShellState.unregisterBar(win)

    Scaled {
        BarContent {
            anchors.fill: parent
            screen: win.modelData
        }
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

    // The volume plate, once.
    LazyLoader {
        active: win.primary

        Osd {}
    }

    // The moving wallpaper, once for every screen (it makes its own windows).
    LazyLoader {
        active: win.primary

        Wallpaper {}
    }

    // How the lock screen ends, on every screen.
    LazyLoader {
        active: win.primary

        Welcome {}
    }

    // A line of the song on the screen, once.
    LazyLoader {
        active: win.primary

        LyricsLine {}
    }

    // The first-run guide, once.
    LazyLoader {
        active: win.primary

        Guide.Main {}
    }

    LazyLoader {
        // Made when first opened, let go a while after it closes.
        active: win.primary && (ShellState.settingsOpen || settingsKeep.running)

        SettingsWindow {}
    }

    Timer {
        id: settingsKeep
        interval: 90000
    }
    Connections {
        target: ShellState
        function onSettingsOpenChanged() {
            if (!ShellState.settingsOpen)
                settingsKeep.restart();
        }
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
        // The first-run guide, again.
        function guide(): void {
            ShellState.guideOpen = !ShellState.guideOpen;
        }
        function close(): void {
            ShellState.guideOpen = false;
            ShellState.closeAll();
        }
        function playPause(): void {
            Media.toggle();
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
        // Whether game mode is on now: "on" or "off".
        function gameState(): string {
            return GameMode.active ? "on" : "off";
        }
        // The sound panel on a page: "play", "mix" or "eq"; again closes it.
        function sound(tab: string): void {
            if (ShellState.openPanel === "media" && ShellState.soundTab === tab)
                ShellState.close();
            else
                ShellState.openSound(tab, ShellState.focusedScreen(), -1);
        }
    }
}

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../common"

// Game mode for the whole shell. On by hand (the control center's toggle,
// `qs ipc call sparkfrost game on`), or by itself while a game's window is
// open (Settings → Game mode). While it is on the shell leaves the machine
// to the game:
// - no motion of its own: Theme.k is 0, so every endless effect stops,
//   panels open at once and pictures stand still;
// - no sound analysis for the bar (cava stops);
// - readings every 10 s instead of every 1–2 s, or none (gameStats), except
//   while a panel that shows them is open;
// - Hyprland without animations, blur and shadows (gameHyprFx; inside Ryoku
//   that is Ryoku's own game mode);
// - only urgent notifications (gameDnd); the bar can hide (gameHideBar).
// The equalizer keeps playing: it is the sound, not the show.
Singleton {
    id: root

    // A game's window is open (not only in front, so alt-tabbing out does
    // not flip the desktop's look back and forth). Titles are read only for
    // windows that look like games, so other windows retitling themselves
    // cost nothing here.
    readonly property var gameWindow: {
        const all = ToplevelManager.toplevels.values;
        for (let i = 0; i < all.length; i++) {
            const cls = all[i]?.appId ?? "";
            const looks = /^steam_app_|\.exe$|^wine|gamescope/i.test(cls);
            const g = Games.detect(cls, looks ? (all[i]?.title ?? "") : "", "", -1);
            if (g)
                return g;
        }
        return null;
    }
    readonly property bool gameOpen: root.gameWindow !== null
    // Turned off by hand while a game runs: it stays off until that game
    // closes, then the next game turns it on again.
    property bool declined: false
    onGameOpenChanged: {
        if (!root.gameOpen)
            root.declined = false;
    }

    readonly property bool manual: Hypr.gameMode
    readonly property bool auto: Settings.o.gameAuto && root.gameOpen && !root.declined && !root.manual
    readonly property bool active: root.manual || root.auto

    function set(on) {
        if (on === root.active)
            return;
        if (on) {
            root.declined = false;
            Hypr.setGameMode(true);
        } else {
            if (root.manual)
                Hypr.setGameMode(false);
            if (root.gameOpen)
                root.declined = true;
        }
    }
    function toggle() {
        root.set(!root.active);
    }

    Binding {
        target: ShellState
        property: "quiet"
        value: root.active
    }

    // Hyprland's own effects. Inside Ryoku its game mode owns them, so there
    // turning ours on by itself only quiets the shell.
    readonly property bool calm: root.active && Settings.o.gameHyprFx && !Host.inRyoku
    onCalmChanged: Hypr.calm(root.calm)
}

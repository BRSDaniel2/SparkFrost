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
// - no endless motion: Theme.live is false, so the stardust, the turning
//   rings, glints and GIFs stand still (a panel you open still opens as
//   usual: game mode never changes how long an animation lasts);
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
    // not flip the desktop's look back and forth).
    readonly property var gameWindow: Games.opened
    readonly property bool gameOpen: root.gameWindow !== null
    // Turned off by hand while a game runs: it stays off until that game
    // closes, then the next game turns it on again.
    property bool declined: false
    onGameOpenChanged: {
        if (!root.gameOpen)
            root.declined = false;
    }

    readonly property bool manual: Hypr.gameMode
    // A game is open and you have not turned it off for this game.
    readonly property bool wanted: Settings.o.gameAuto && root.gameOpen && !root.declined
    readonly property bool auto: root.wanted && !root.manual
    readonly property bool active: root.manual || root.auto

    // On: during a game that only means "as it was", so it goes back to
    // automatic (it ends with the game); without a game it is on by hand.
    // Off during a game: off until that game closes.
    function set(on) {
        if (on === root.active)
            return;
        if (on) {
            root.declined = false;
            if (!(Settings.o.gameAuto && root.gameOpen))
                Hypr.setGameMode(true);
        } else {
            root.ryokuByUs = false;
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

    // Hyprland's own effects. On its own SparkFrost turns them off itself.
    // Inside Ryoku they belong to Ryoku's game mode: with a game open it is
    // turned on for the game and off again when the game closes (only if we
    // were the ones who turned it on).
    readonly property bool calm: root.active && Settings.o.gameHyprFx && !Host.inRyoku
    onCalmChanged: Hypr.calm(root.calm)

    property bool ryokuByUs: false
    // Ryoku's own toggle (its deck, a key) turned game mode off while we had
    // it on for a game: that is the user saying no for this game, as the
    // control center's toggle does. Without this the automatic mode kept the
    // shell still until the game closed. Our own turning off clears ryokuByUs
    // first, so it does not count.
    Connections {
        target: Hypr
        function onGameModeChanged() {
            if (Hypr.gameMode || !root.ryokuByUs)
                return;
            root.ryokuByUs = false;
            if (root.gameOpen)
                root.declined = true;
        }
    }
    readonly property bool ryokuWanted: Host.inRyoku && Settings.o.gameHyprFx && root.wanted
    onRyokuWantedChanged: {
        if (root.ryokuWanted && !Hypr.gameMode) {
            root.ryokuByUs = true;
            Hypr.setGameMode(true);
        } else if (!root.ryokuWanted && root.ryokuByUs) {
            root.ryokuByUs = false;
            if (Hypr.gameMode)
                Hypr.setGameMode(false);
        }
    }
}

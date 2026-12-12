pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../common"

// Talks to Hyprland in either config language: the Lua config of 0.56+
// (`hyprctl eval`, `hl.dsp.*`) or the classic hyprlang one (`keyword`).
Singleton {
    id: root

    property bool lua: false
    property bool probed: false
    // When SparkFrost last changed the compositor itself, so a reload event
    // that follows its own change does not set off another one.
    property real lastApply: 0

    function focusWorkspace(id) {
        if (root.lua)
            Hyprland.dispatch(`hl.dsp.focus({ workspace = '${id}' })`);
        else
            Hyprland.dispatch(`workspace ${id}`);
    }

    function cycleWorkspace(delta) {
        const current = Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1;
        root.focusWorkspace(Math.max(1, current + delta));
    }

    // Blur behind every SparkFrost layer, our own entrance animations instead of
    // Hyprland's, and a low alpha cut-off so empty gaps stay sharp.
    // The bar redraws every frame (its stardust never stops), and Hyprland
    // would re-blur its whole width plus a wide margin each time. With xray
    // it uses the cached blur of the wallpaper instead, which only changes
    // when the wallpaper does; nothing else ever sits behind a top bar.
    function applyLayerRules() {
        root.lastApply = Date.now();
        if (root.lua) {
            Quickshell.execDetached(["hyprctl", "eval", "hl.layer_rule({ name = 'sparkfrost:glass', match = { namespace = 'sparkfrost-.*' }, blur = true, ignore_alpha = 0.05, no_anim = true }) hl.layer_rule({ name = 'sparkfrost:bar', match = { namespace = 'sparkfrost-bar' }, xray = true })"]);
        } else {
            Quickshell.execDetached(["hyprctl", "--batch", "keyword layerrule blur,sparkfrost-.* ; keyword layerrule ignorealpha 0.05,sparkfrost-.* ; keyword layerrule noanim,sparkfrost-.* ; keyword layerrule xray 1,sparkfrost-bar"]);
        }
    }

    // The blur size is a global compositor setting. Inside Ryoku it belongs to
    // Ryoku Settings > Window Manager, so SparkFrost only sets it on its own.
    function applyBlurSize() {
        if (!ShellState.standalone || !Settings.o.hyprBlur)
            return;
        const size = Math.max(1, Math.round(Settings.o.blur / 2));
        if (root.lua)
            Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { blur = { enabled = true, size = ${size}, passes = 3 } } })`]);
        else
            Quickshell.execDetached(["hyprctl", "--batch", `keyword decoration:blur:enabled 1 ; keyword decoration:blur:size ${size} ; keyword decoration:blur:passes 3`]);
    }

    // Game mode by hand. Inside Ryoku it is the shell's own
    // (Toggles.gameMode), which the rest of the desktop follows. What it
    // does in SparkFrost, and when it comes on by itself: GameMode.qml.
    readonly property bool gameMode: Host.inRyoku ? Host.ryoku.gameMode : root.ownGameMode
    property bool ownGameMode: false

    function setGameMode(on) {
        if (Host.inRyoku) {
            if (Host.ryoku.gameMode !== on)
                Host.ryoku.toggleGame();
            return;
        }
        root.ownGameMode = on;
    }

    // Hyprland without animations, blur and shadows while a game plays.
    // Coming back reloads your own config, which brings back exactly what
    // you had (and our layer rules after it).
    property bool calmOn: false
    function calm(on) {
        if (on === root.calmOn)
            return;
        root.calmOn = on;
        if (!on) {
            if (ShellState.standalone)
                Quickshell.execDetached(["hyprctl", "reload"]);
            else
                Quickshell.execDetached(["ryoku", "wm", "act", "config.reload"]);
            return;
        }
        root.applyCalm();
    }
    function applyCalm() {
        root.lastApply = Date.now();
        if (root.lua)
            Quickshell.execDetached(["hyprctl", "eval", "hl.config({ animations = { enabled = false }, decoration = { blur = { enabled = false }, shadow = { enabled = false } } })"]);
        else
            Quickshell.execDetached(["hyprctl", "--batch", "keyword animations:enabled 0 ; keyword decoration:blur:enabled 0 ; keyword decoration:shadow:enabled 0"]);
    }

    function applyAll() {
        root.applyLayerRules();
        root.applyBlurSize();
    }

    Timer {
        id: blurDebounce
        interval: 250
        onTriggered: root.applyBlurSize()
    }

    // A config reload drops rules added at runtime, and Ryoku reloads the
    // config whenever a setting changes. Put ours back, and game mode with it.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "configreloaded" || !root.probed || Date.now() - root.lastApply < 1500)
                return;
            root.applyLayerRules();
            root.applyBlurSize();
            if (root.calmOn)
                root.applyCalm();
        }
    }

    Connections {
        target: Settings.o
        function onBlurChanged() {
            if (root.probed)
                blurDebounce.restart();
        }
        function onHyprBlurChanged() {
            if (root.probed)
                root.applyBlurSize();
        }
    }

    Cmd {
        id: probe
    }

    Component.onCompleted: probe.run(["hyprctl", "eval", "return 1"], text => {
        root.lua = !/unknown request|invalid|not supported/i.test(String(text));
        root.probed = true;
        root.applyAll();
    })
}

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
    function applyLayerRules() {
        if (root.lua) {
            Quickshell.execDetached(["hyprctl", "eval", "hl.layer_rule({ name = 'sparkfrost:glass', match = { namespace = 'sparkfrost-.*' }, blur = true, ignore_alpha = 0.05, no_anim = true })"]);
        } else {
            Quickshell.execDetached(["hyprctl", "--batch", "keyword layerrule blur,sparkfrost-.* ; keyword layerrule ignorealpha 0.05,sparkfrost-.* ; keyword layerrule noanim,sparkfrost-.*"]);
        }
    }

    function applyBlurSize() {
        if (!Settings.o.hyprBlur)
            return;
        const size = Math.max(1, Math.round(Settings.o.blur / 2));
        if (root.lua)
            Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { blur = { enabled = true, size = ${size}, passes = 3 } } })`]);
        else
            Quickshell.execDetached(["hyprctl", "--batch", `keyword decoration:blur:enabled 1 ; keyword decoration:blur:size ${size} ; keyword decoration:blur:passes 3`]);
    }

    // Game mode: no animations, blur or shadows while it is on.
    function setGameMode(on) {
        const v = on ? "false" : "true";
        if (root.lua)
            Quickshell.execDetached(["hyprctl", "eval", `hl.config({ animations = { enabled = ${v} }, decoration = { blur = { enabled = ${v} }, shadow = { enabled = ${v} } } })`]);
        else {
            const n = on ? 0 : 1;
            Quickshell.execDetached(["hyprctl", "--batch", `keyword animations:enabled ${n} ; keyword decoration:blur:enabled ${n} ; keyword decoration:shadow:enabled ${n}`]);
        }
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

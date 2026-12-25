pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../common"

// Hyprland, when SparkFrost runs on its own (Compositor.qml loads it; inside
// Ryoku, Ryoku's Wm speaks for every compositor and this file is not even in
// the package). Talks to Hyprland in either config language: the Lua config
// of 0.56+ (`hyprctl eval`, `hl.dsp.*`) or the classic hyprlang one
// (`keyword`).
Scope {
    id: root

    readonly property string kind: "hyprland"
    readonly property bool fixed: true
    readonly property bool perOutput: false

    readonly property var workspaces: Hyprland.workspaces.values.filter(w => w.id > 0).map(w => {
        const list = w.toplevels?.values ?? null;
        return {
            id: w.id,
            index: w.id,
            name: w.name,
            output: w.monitor?.name ?? "",
            active: w.monitor?.activeWorkspace?.id === w.id,
            focused: Hyprland.focusedWorkspace?.id === w.id,
            urgent: w.urgent === true,
            windows: list ? list.length : -1,
            apps: list ? list.map(t => String(t?.wayland?.appId ?? t?.lastIpcObject?.class ?? "")) : [],
            fullscreen: w.hasFullscreen === true
        };
    })
    readonly property string focusedOutput: Hyprland.focusedMonitor?.name ?? ""
    readonly property string focusedTitle: Hyprland.activeToplevel?.title ?? ""
    // hyprpaper names the wallpaper on each output.
    readonly property string wallpaperProbe: "hyprctl hyprpaper listactive 2>/dev/null | sed -n 's/^[^=]*= *//p' | head -n1"

    function hasFullscreen(output) {
        const m = Hyprland.monitors.values.find(m => m.name === output);
        return m?.activeWorkspace?.hasFullscreen ?? false;
    }
    function focusWorkspace(ws) {
        const id = ws?.index ?? ws?.id;
        if (!(id > 0))
            return;
        if (root.lua)
            Hyprland.dispatch(`hl.dsp.focus({ workspace = '${id}' })`);
        else
            Hyprland.dispatch(`workspace ${id}`);
    }
    function cycleWorkspace(delta, output) {
        const current = Hyprland.focusedMonitor?.activeWorkspace?.id ?? 1;
        root.focusWorkspace({
            index: Math.max(1, current + delta)
        });
    }

    function openWindows() {
        return Hyprland.toplevels.values.filter(t => t?.wayland).map(t => ({
                    key: "h" + t.address,
                    id: String(t.address),
                    toplevel: t.wayland,
                    appId: t.wayland.appId || "",
                    title: t.wayland.title || t.title || "",
                    workspace: String(t.workspace?.id ?? ""),
                    width: t.lastIpcObject?.size?.[0] ?? 0,
                    height: t.lastIpcObject?.size?.[1] ?? 0
                }));
    }
    function focusWindow(w) {
        w.toplevel.activate();
    }
    readonly property bool moves: true
    function moveWindow(w, ws) {
        const n = ws?.index ?? ws?.id, at = "address:0x" + w.id.replace(/^0x/, "");
        if (!(n > 0))
            return;
        if (root.lua)
            Hyprland.dispatch(`hl.dsp.window.move({ workspace = '${n}', window = '${at}', follow = false })`);
        else
            Hyprland.dispatch(`movetoworkspacesilent ${n},${at}`);
    }

    property bool lua: false
    property bool probed: false
    // When SparkFrost last changed the compositor itself, so a reload event
    // that follows its own change does not set off another one.
    property real lastApply: 0

    // Blur behind every SparkFrost layer, our own entrance animations instead of
    // Hyprland's, and a low alpha cut-off so empty gaps stay sharp. With xray
    // the bar uses the cached blur of the wallpaper, which only changes when
    // the wallpaper does: nothing else ever sits behind a top bar. The end of
    // the lock screen (sparkfrost_welcome) has clear gaps, never blurred ones.
    function applyLayerRules() {
        root.lastApply = Date.now();
        if (root.lua)
            Quickshell.execDetached(["hyprctl", "eval", "hl.layer_rule({ name = 'sparkfrost:glass', match = { namespace = 'sparkfrost-.*' }, blur = true, ignore_alpha = 0.05, no_anim = true }) hl.layer_rule({ name = 'sparkfrost:bar', match = { namespace = 'sparkfrost-bar' }, xray = true }) hl.layer_rule({ name = 'sparkfrost:welcome', match = { namespace = 'sparkfrost_welcome' }, no_anim = true })"]);
        else
            // 0.53 changed how a rule is written: the new way first, and the
            // old one where Hyprland answers anything but "ok".
            Quickshell.execDetached(["sh", "-c", 'r=$(hyprctl --batch "$1" | tr -d "[:space:]"); [ -z "$(printf %s "$r" | sed "s/ok//g")" ] || exec hyprctl --batch "$2"', "sh", "keyword layerrule blur on, match:namespace sparkfrost-.* ; keyword layerrule ignore_alpha 0.05, match:namespace sparkfrost-.* ; keyword layerrule no_anim on, match:namespace sparkfrost-.* ; keyword layerrule xray 1, match:namespace sparkfrost-bar ; keyword layerrule no_anim on, match:namespace sparkfrost_welcome", "keyword layerrule blur,sparkfrost-.* ; keyword layerrule ignorealpha 0.05,sparkfrost-.* ; keyword layerrule noanim,sparkfrost-.* ; keyword layerrule xray 1,sparkfrost-bar ; keyword layerrule noanim,sparkfrost_welcome"]);
    }

    // The blur size is a global compositor setting, so it is set only with
    // Settings → Appearance → Hyprland blur on.
    function applyBlurSize() {
        if (!Settings.o.hyprBlur)
            return;
        const size = Math.max(1, Math.round(Settings.o.blur / 2));
        if (root.lua)
            Quickshell.execDetached(["hyprctl", "eval", `hl.config({ decoration = { blur = { enabled = true, size = ${size}, passes = 3 } } })`]);
        else
            Quickshell.execDetached(["hyprctl", "--batch", `keyword decoration:blur:enabled 1 ; keyword decoration:blur:size ${size} ; keyword decoration:blur:passes 3`]);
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
            Quickshell.execDetached(["hyprctl", "reload"]);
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

    Timer {
        id: blurDebounce
        interval: 250
        onTriggered: root.applyBlurSize()
    }

    // A config reload drops rules added at runtime. Put ours back, and game
    // mode with it.
    //
    // Hyprland can give a workspace a new id (changeworkspaceid); Quickshell
    // 0.3.2 keeps the old one, so a click would go to the wrong workspace.
    // Asking for the list again brings the new ids.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "changeworkspaceid") {
                Hyprland.refreshWorkspaces();
                return;
            }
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
        root.lua = !/unknown request|invalid|not supported|only supported/i.test(String(text));
        root.probed = true;
        root.applyLayerRules();
        root.applyBlurSize();
    })
}

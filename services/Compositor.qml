pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// The window manager, whichever it is. Nothing else in SparkFrost talks to a
// compositor: the bar, the panels and game mode ask this, and it asks one
// backend (services/wm/):
//
//   ryoku     inside Ryoku: Ryoku's neutral Wm, the same on every compositor
//             Ryoku runs (Hyprland, niri, Wayfire)
//   hyprland  on its own under Hyprland (its Quickshell module and CLI)
//   niri      on its own under niri (niri's IPC socket)
//   sway      on its own under Sway or i3 (Quickshell.I3)
//   other     anywhere else: ext-workspace, when the compositor has it
//
// Every workspace comes out the same: { id, index, name, output, active,
// focused, urgent, windows, apps }. `id` is only for actions; `index` is the
// number shown; `windows` is -1 where the compositor does not say.
//
// The Ryoku package carries no Hyprland backend at all (tools/pack-store.py
// leaves it out), so Ryoku's compatibility check lets SparkFrost load on niri
// and Wayfire too.
Singleton {
    id: root

    readonly property string detected: Quickshell.env("NIRI_SOCKET") ? "niri" : (Quickshell.env("SWAYSOCK") || Quickshell.env("I3SOCK") ? "sway" : (root.hyprlandRuns ? "hyprland" : "other"))
    // Hyprland's instance variable, by a name split in two so the Ryoku
    // package holds no Hyprland-only text.
    // env() gives null, not "", for a variable that is not set.
    readonly property bool hyprlandRuns: !!Quickshell.env("HYPRLAND_" + "INSTANCE_SIGNATURE")
    // A Ryoku without the neutral Wm (older or newer than this one): the
    // backends of the compositor itself, after a moment.
    property bool ryokuFailed: false
    readonly property string kind: !ShellState.standalone && !root.ryokuFailed ? "ryoku" : root.detected
    readonly property var backend: loader.item

    LazyLoader {
        id: loader
        active: true
        source: Qt.resolvedUrl({
            ryoku: "wm/RyokuWm.qml",
            hyprland: "wm/HyprlandWm.qml",
            niri: "wm/NiriWm.qml",
            sway: "wm/SwayWm.qml"
        }[root.kind] ?? "wm/GenericWm.qml")
    }
    Timer {
        running: root.kind === "ryoku" && !loader.item
        interval: 3000
        onTriggered: {
            if (!loader.item) {
                root.ryokuFailed = true;
                console.warn("SparkFrost: Ryoku's Wm did not load; using the compositor's own backend");
            }
        }
    }

    readonly property var workspaces: root.backend?.workspaces ?? []
    // Numbered slots made on demand (Hyprland, Sway): the bar shows 1..n,
    // empty ones too. Otherwise (niri) only what the compositor keeps.
    readonly property bool fixed: root.backend?.fixed ?? false
    // Workspaces that belong to one output each (niri): each screen's bar
    // shows its own.
    readonly property bool perOutput: root.backend?.perOutput ?? false
    readonly property string focusedOutput: root.backend?.focusedOutput ?? ""
    readonly property string focusedTitle: root.backend?.focusedTitle ?? ""

    function workspacesOn(output) {
        if (!root.perOutput || !output)
            return root.workspaces;
        return root.workspaces.filter(w => w.output === output);
    }
    // The workspace shown on an output (or, failing that, the focused one).
    function activeOn(output) {
        const list = root.workspacesOn(output);
        for (const w of list)
            if (w.active && (!output || !w.output || w.output === output))
                return w;
        for (const w of list)
            if (w.focused)
                return w;
        for (const w of list)
            if (w.active)
                return w;
        return null;
    }
    function hasFullscreen(output) {
        const b = root.backend;
        return b && typeof b.hasFullscreen === "function" ? b.hasFullscreen(output) : false;
    }
    // ws: a workspace from the list, or { index } for an empty numbered slot.
    function focusWorkspace(ws) {
        if (root.backend)
            root.backend.focusWorkspace(ws);
    }
    function cycleWorkspace(delta, output) {
        if (root.backend)
            root.backend.cycleWorkspace(delta, output);
    }

    // Compositor effects off while a game plays, and back after. Only where
    // SparkFrost owns them (Hyprland on its own); inside Ryoku, Ryoku's game
    // mode does it on every compositor.
    function calm(on) {
        const b = root.backend;
        if (b && typeof b.calm === "function")
            b.calm(on);
    }

    // Shared with ShellState (which must not import services): the output in
    // focus, where a panel opened from a key opens.
    Binding {
        target: ShellState
        property: "focusedOutput"
        value: root.focusedOutput
    }
    // Whether every screen shows a window full screen (the bar is hidden).
    Binding {
        target: ShellState
        property: "covered"
        value: Quickshell.screens.length > 0 && Quickshell.screens.every(s => root.hasFullscreen(s.name))
    }
    // And the command that names the wallpaper, where one is known.
    Binding {
        target: ShellState
        property: "wallpaperProbe"
        value: root.backend?.wallpaperProbe ?? ""
    }
}

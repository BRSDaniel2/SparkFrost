pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.WindowManager

// Any other compositor (COSMIC, labwc, mango, river, Wayfire, …) when
// SparkFrost runs on its own: workspaces from the ext-workspace protocol,
// where the compositor has it, and the focused window from foreign-toplevel.
// Without ext-workspace the bar simply shows no workspaces.
Scope {
    id: root

    readonly property string kind: "other"
    readonly property bool fixed: false
    // COSMIC and mango keep a set of workspaces on each output; labwc has one
    // set over all of them.
    readonly property bool perOutput: Quickshell.screens.length > 1 && root.sets.length > 0 && root.sets.every(s => (s.projection?.screens?.length ?? 0) === 1)

    readonly property var sets: Array.from(WindowManager.windowsets ?? []).filter(s => s && s.shouldDisplay !== false)
    readonly property var workspaces: {
        const count = {};
        const at = s => s.coordinates?.length > 0 ? s.coordinates[s.coordinates.length - 1] : 0;
        return root.sets.map((s, i) => ({
                    s: s,
                    i: i,
                    out: root.perOutput ? s.projection.screens[0]?.name ?? "" : ""
                })).sort((a, b) => a.out !== b.out ? (a.out < b.out ? -1 : 1) : at(a.s) - at(b.s) || a.i - b.i).map(e => {
            const n = count[e.out] = (count[e.out] ?? 0) + 1;
            return {
                id: (e.s.id || e.s.name) + (e.s.id || !e.out ? "" : "@" + e.out),
                index: n,
                name: e.s.name,
                output: e.out,
                active: e.s.active === true,
                focused: e.s.active === true && (!e.out || !root.focusedOutput || e.out === root.focusedOutput),
                urgent: e.s.urgent === true,
                windows: -1,
                apps: [],
                fullscreen: false,
                handle: e.s
            };
        });
    }
    readonly property string focusedOutput: ToplevelManager.activeToplevel?.screens?.[0]?.name ?? ""
    readonly property string focusedTitle: ToplevelManager.activeToplevel?.title ?? ""

    function focusWorkspace(ws) {
        const s = ws?.handle ?? root.workspaces.find(w => w.id === ws?.id || w.index === ws?.index)?.handle;
        if (s && s.canActivate !== false && typeof s.activate === "function")
            s.activate();
    }
    function cycleWorkspace(delta, output) {
        const list = root.workspaces.filter(w => !output || !w.output || w.output === output);
        const at = list.findIndex(w => w.active);
        const next = list[Math.max(0, Math.min(list.length - 1, at + delta))];
        if (next)
            root.focusWorkspace(next);
    }
}

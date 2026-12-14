pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.WindowManager

// Any other compositor (KDE, labwc, river, …) when SparkFrost runs on its
// own: workspaces from the ext-workspace protocol, where the compositor has
// it, and the focused window from foreign-toplevel. Without ext-workspace the
// bar simply shows no workspaces.
Scope {
    id: root

    readonly property string kind: "other"
    readonly property bool fixed: false
    readonly property bool perOutput: false

    readonly property var sets: WindowManager.windowsets ?? []
    readonly property var workspaces: root.sets.map((s, i) => ({
                id: s.name,
                index: i + 1,
                name: s.name,
                output: "",
                active: s.active === true,
                focused: s.active === true,
                urgent: s.urgent === true,
                windows: -1,
                apps: [],
                fullscreen: false,
                handle: s
            }))
    readonly property string focusedOutput: ""
    readonly property string focusedTitle: ToplevelManager.activeToplevel?.title ?? ""

    function focusWorkspace(ws) {
        const s = ws?.handle ?? root.sets.find(s => s.name === ws?.id);
        if (s && s.canActivate !== false && typeof s.activate === "function")
            s.activate();
    }
    function cycleWorkspace(delta, output) {
        const list = root.workspaces;
        const at = list.findIndex(w => w.active);
        const next = list[Math.max(0, Math.min(list.length - 1, at + delta))];
        if (next)
            root.focusWorkspace(next);
    }
}

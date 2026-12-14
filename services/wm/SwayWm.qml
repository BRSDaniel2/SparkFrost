pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland

// Sway (and i3), when SparkFrost runs on its own, through Quickshell's I3
// module. Workspaces are numbered and shared by the outputs, like Hyprland's;
// Sway's IPC does not say how many windows each holds.
Scope {
    id: root

    readonly property string kind: "sway"
    readonly property bool fixed: true
    readonly property bool perOutput: false

    readonly property var workspaces: I3.workspaces.values.filter(w => w.number > 0).map(w => ({
                id: w.number,
                index: w.number,
                name: w.name,
                output: w.monitor?.name ?? "",
                active: w.active === true,
                focused: w.focused === true,
                urgent: w.urgent === true,
                windows: -1,
                apps: [],
                fullscreen: false
            }))
    readonly property string focusedOutput: I3.focusedMonitor?.name ?? ""
    readonly property string focusedTitle: ToplevelManager.activeToplevel?.title ?? ""

    function focusWorkspace(ws) {
        const n = ws?.index ?? ws?.id;
        if (n > 0)
            I3.dispatch(`workspace number ${n}`);
    }
    function cycleWorkspace(delta, output) {
        I3.dispatch(delta > 0 ? "workspace next_on_output" : "workspace prev_on_output");
    }
}

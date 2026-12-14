pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

// Inside Ryoku: Ryoku's neutral Wm, the same on every compositor Ryoku runs
// (Hyprland, niri, Wayfire), as its bar-style guide asks: a style never
// talks to a compositor itself. Compositor.qml loads this only inside Ryoku;
// on its own SparkFrost never imports Ryoku.Ui.Singletons.
Scope {
    id: root

    readonly property string kind: "ryoku"
    // "fixed": numbered workspaces (Hyprland); "dynamic": each output keeps
    // its own list (niri).
    readonly property bool fixed: Wm.workspaceModel !== "dynamic"
    readonly property bool perOutput: Wm.workspaceModel === "dynamic"

    readonly property var workspaces: (Wm.workspaces || []).filter(w => w.special !== true).map((w, i) => {
        const key = w.id !== undefined && w.id !== "" ? w.id : w.name;
        const list = Wm.windowsOnWorkspace(key) || [];
        const number = Number(w.index !== undefined ? w.index : w.name);
        return {
            id: key,
            index: Number.isFinite(number) && number > 0 ? number : i + 1,
            name: w.name || String(key),
            output: w.output || "",
            active: w.active === true,
            focused: w.active === true && (w.output || "") === Wm.focusedOutput,
            urgent: w.urgent === true,
            windows: list.length > 0 ? list.length : Math.max(0, Number(w.windows) || 0),
            apps: list.map(x => String(x.appId || "")),
            fullscreen: w.fullscreen === true
        };
    })
    readonly property string focusedOutput: Wm.focusedOutput || ""
    readonly property string focusedTitle: Wm.focusedWindow ? (Wm.focusedWindow.title || "") : ""

    function hasFullscreen(output) {
        return Wm.outputHasFullscreen(output);
    }
    // A numbered slot that does not exist yet is addressed by its number,
    // which Ryoku's fixed model accepts.
    function focusWorkspace(ws) {
        Wm.focusWorkspace(ws?.id !== undefined ? ws.id : String(ws?.index ?? 1));
    }
    function cycleWorkspace(delta, output) {
        Wm.cycleWorkspace(delta);
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// KDE Plasma (KWin), when SparkFrost runs on its own. KWin has neither
// ext-workspace nor foreign-toplevel, but it tells its virtual desktops over
// D-Bus: one gdbus listens (it sleeps until KWin speaks), another reads them
// after each change. The names of windows stay unknown.
Scope {
    id: root

    readonly property string kind: "kde"
    readonly property bool fixed: false
    readonly property bool perOutput: false
    readonly property string focusedOutput: ""
    readonly property string focusedTitle: ToplevelManager.activeToplevel?.title ?? ""

    property var desktops: []       // [{ id, name }]
    property string current: ""
    readonly property var workspaces: root.desktops.map((d, i) => ({
                id: d.id,
                index: i + 1,
                name: d.name,
                output: "",
                active: d.id === root.current,
                focused: d.id === root.current,
                urgent: false,
                windows: -1,
                apps: [],
                fullscreen: false
            }))

    readonly property var bus: ["--session", "--dest", "org.kde.KWin", "--object-path", "/VirtualDesktopManager"]

    function focusWorkspace(ws) {
        const d = root.desktops.find(d => d.id === ws?.id) ?? root.desktops[(ws?.index ?? 0) - 1];
        if (d)
            Quickshell.execDetached(["gdbus", "call"].concat(root.bus, ["--method", "org.freedesktop.DBus.Properties.Set", "org.kde.KWin.VirtualDesktopManager", "current", "<'" + d.id + "'>"]));
    }
    function cycleWorkspace(delta, output) {
        const at = root.desktops.findIndex(d => d.id === root.current);
        const next = root.desktops[Math.max(0, Math.min(root.desktops.length - 1, at + delta))];
        if (next && next.id !== root.current)
            root.focusWorkspace(next);
    }

    // GVariant's text: 'current': <'id'>, 'desktops': <[(uint32 0, 'id', 'name'), (1, …)]>.
    // A name with an apostrophe comes in double quotes.
    function read(text) {
        const now = text.match(/'current': <'([^']*)'>/);
        if (!now)
            return;
        const list = [], each = /\((?:uint32 )?(\d+), '([^']*)', (?:'((?:[^'\\]|\\.)*)'|"((?:[^"\\]|\\.)*)")\)/g;
        let m;
        while ((m = each.exec(text)) !== null)
            list.push({
                at: Number(m[1]),
                id: m[2],
                name: (m[3] ?? m[4] ?? "").replace(/\\(.)/g, "$1")
            });
        list.sort((a, b) => a.at - b.at);
        root.current = now[1];
        if (JSON.stringify(list) !== JSON.stringify(root.desktops))
            root.desktops = list;
    }

    Process {
        id: reader
        property bool again: false
        command: ["gdbus", "call"].concat(root.bus, ["--method", "org.freedesktop.DBus.Properties.GetAll", "org.kde.KWin.VirtualDesktopManager"])
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.read(text)
        }
        onExited: {
            if (reader.again) {
                reader.again = false;
                settle.restart();
            }
        }
    }
    // A burst of signals is one reading; one that comes during a reading is
    // read after it.
    Timer {
        id: settle
        interval: 30
        onTriggered: {
            if (reader.running)
                reader.again = true;
            else
                reader.running = true;
        }
    }
    Process {
        id: listener
        property int falls: 0
        property real since: Date.now()
        command: ["gdbus", "monitor"].concat(root.bus)
        running: true
        stdout: SplitParser {
            onRead: line => settle.restart()
        }
        onExited: {
            listener.falls = Date.now() - listener.since > 60000 ? 0 : listener.falls + 1;
            if (listener.falls < 6)
                relisten.restart();
        }
    }
    Timer {
        id: relisten
        interval: 3000
        onTriggered: {
            listener.since = Date.now();
            listener.running = true;
            settle.restart();
        }
    }
}

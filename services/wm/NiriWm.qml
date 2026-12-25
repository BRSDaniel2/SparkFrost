pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// niri, when SparkFrost runs on its own. Quickshell has no niri module, so
// this speaks niri's IPC itself, over the socket in $NIRI_SOCKET: one
// connection holds the event stream (the full state comes first, then every
// change), another carries actions. No process is started and nothing polls.
//
// niri's workspaces belong to one output each and come and go (there is
// always one empty at the end), so the bar shows each screen's own.
Scope {
    id: root

    readonly property string kind: "niri"
    readonly property bool fixed: false
    readonly property bool perOutput: true
    readonly property string socketPath: Quickshell.env("NIRI_SOCKET") ?? ""

    // niri's own Workspace and Window objects, as the stream gives them.
    property var spaces: []
    property var wins: ({})

    readonly property var workspaces: {
        const byWs = {};
        for (const id in root.wins) {
            const w = root.wins[id];
            const key = String(w.workspace_id);
            (byWs[key] = byWs[key] || []).push(w);
        }
        return root.spaces.map(s => {
            const list = byWs[String(s.id)] || [];
            return {
                id: s.id,
                index: s.idx,
                name: s.name || String(s.idx),
                output: s.output || "",
                active: s.is_active === true,
                focused: s.is_focused === true,
                urgent: s.is_urgent === true,
                windows: list.length,
                apps: list.map(w => String(w.app_id || "")),
                fullscreen: false
            };
        }).sort((a, b) => a.output === b.output ? a.index - b.index : (a.output < b.output ? -1 : 1));
    }
    readonly property string focusedOutput: {
        for (const s of root.spaces)
            if (s.is_focused)
                return s.output || "";
        return "";
    }
    readonly property string focusedTitle: {
        for (const id in root.wins)
            if (root.wins[id].is_focused)
                return root.wins[id].title || "";
        return "";
    }

    function focusWorkspace(ws) {
        const ref = ws?.id !== undefined ? {
            Id: ws.id
        } : {
            Index: ws?.index ?? 1
        };
        root.send({
            Action: {
                FocusWorkspace: {
                    reference: ref
                }
            }
        });
    }
    function cycleWorkspace(delta, output) {
        root.send({
            Action: delta > 0 ? {
                FocusWorkspaceDown: {}
            } : {
                FocusWorkspaceUp: {}
            }
        });
    }

    // niri knows where each window is, foreign-toplevel has its handle: they
    // are matched by program and title.
    function openWindows() {
        const free = Array.from(ToplevelManager.toplevels?.values ?? []);
        return Object.values(root.wins).map(w => {
            const same = t => (t?.appId || "") === (w.app_id || "");
            let at = free.findIndex(t => same(t) && t.title === w.title);
            if (at < 0)
                at = free.findIndex(same);
            return {
                key: "n" + w.id,
                id: w.id,
                toplevel: at < 0 ? null : free.splice(at, 1)[0],
                appId: w.app_id || "",
                title: w.title || "",
                workspace: String(w.workspace_id ?? ""),
                width: w.layout?.window_size?.[0] ?? 0,
                height: w.layout?.window_size?.[1] ?? 0
            };
        });
    }
    function focusWindow(w) {
        root.send({
            Action: {
                FocusWindow: {
                    id: w.id
                }
            }
        });
    }
    readonly property bool moves: true
    function moveWindow(w, ws) {
        root.send({
            Action: {
                MoveWindowToWorkspace: {
                    window_id: w.id,
                    reference: {
                        Id: ws.id
                    },
                    focus: false
                }
            }
        });
    }

    // ── The event stream

    function apply(line) {
        let ev;
        try {
            ev = JSON.parse(line);
        } catch (e) {
            return;
        }
        if (!ev || ev.Ok !== undefined || ev.Err !== undefined)
            return;
        if (ev.WorkspacesChanged) {
            root.spaces = ev.WorkspacesChanged.workspaces || [];
        } else if (ev.WorkspaceActivated) {
            const id = ev.WorkspaceActivated.id;
            const focused = ev.WorkspaceActivated.focused === true;
            const target = root.spaces.find(s => s.id === id);
            const out = target ? target.output : null;
            root.spaces = root.spaces.map(s => Object.assign({}, s, {
                is_active: s.output === out ? s.id === id : s.is_active,
                is_focused: focused ? s.id === id : s.is_focused
            }));
        } else if (ev.WorkspaceUrgencyChanged) {
            const u = ev.WorkspaceUrgencyChanged;
            root.spaces = root.spaces.map(s => s.id === u.id ? Object.assign({}, s, {
                is_urgent: u.urgent === true
            }) : s);
        } else if (ev.WorkspaceActiveWindowChanged) {
            const a = ev.WorkspaceActiveWindowChanged;
            root.spaces = root.spaces.map(s => s.id === a.workspace_id ? Object.assign({}, s, {
                active_window_id: a.active_window_id
            }) : s);
        } else if (ev.WindowsChanged) {
            const m = {};
            for (const w of ev.WindowsChanged.windows || [])
                m[w.id] = w;
            root.wins = m;
        } else if (ev.WindowOpenedOrChanged) {
            const w = ev.WindowOpenedOrChanged.window;
            const m = {};
            for (const id in root.wins)
                m[id] = w.is_focused && root.wins[id].is_focused ? Object.assign({}, root.wins[id], {
                    is_focused: false
                }) : root.wins[id];
            m[w.id] = w;
            root.wins = m;
        } else if (ev.WindowClosed) {
            const m = Object.assign({}, root.wins);
            delete m[ev.WindowClosed.id];
            root.wins = m;
        } else if (ev.WindowFocusChanged) {
            const focus = ev.WindowFocusChanged.id;
            const m = {};
            for (const id in root.wins) {
                const w = root.wins[id];
                const now = w.id === focus;
                m[id] = w.is_focused === now ? w : Object.assign({}, w, {
                    is_focused: now
                });
            }
            root.wins = m;
        } else if (ev.WindowUrgencyChanged) {
            const u = ev.WindowUrgencyChanged;
            if (root.wins[u.id]) {
                const m = Object.assign({}, root.wins);
                m[u.id] = Object.assign({}, m[u.id], {
                    is_urgent: u.urgent === true
                });
                root.wins = m;
            }
        }
    }

    Socket {
        id: stream
        path: root.socketPath
        connected: root.socketPath !== ""
        onConnectedChanged: {
            if (stream.connected) {
                stream.write('"EventStream"\n');
                stream.flush();
            } else {
                reconnect.restart();
            }
        }
        parser: SplitParser {
            onRead: line => root.apply(line)
        }
    }
    // niri restarted, or the socket dropped: try again, gently.
    Timer {
        id: reconnect
        interval: 2000
        onTriggered: {
            if (root.socketPath !== "" && !stream.connected)
                stream.connected = true;
        }
    }

    // ── Actions: one request per connection, as niri reads them.

    property var queue: []
    function send(request) {
        root.queue = root.queue.concat([JSON.stringify(request)]);
        if (!actions.connected)
            actions.connected = true;
        else
            root.drain();
    }
    function drain() {
        if (root.queue.length === 0)
            return;
        const next = root.queue[0];
        root.queue = root.queue.slice(1);
        actions.write(next + "\n");
        actions.flush();
    }
    Socket {
        id: actions
        path: root.socketPath
        connected: false
        onConnectedChanged: {
            if (actions.connected)
                root.drain();
        }
        parser: SplitParser {
            onRead: line => {
                // niri answers each request; one request per connection.
                actions.connected = false;
                if (root.queue.length > 0)
                    actions.connected = true;
            }
        }
    }
}

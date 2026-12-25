pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// "From wallpaper" colours. Inside Ryoku its theme daemon writes the whole
// palette of the current wallpaper (Material roles: primary, tertiary, the
// surfaces, the text) to ~/.cache/ryoku/colors.json on every change; that is
// read as it is, so SparkFrost agrees with the rest of the desktop. Alone,
// SparkFrost finds the wallpaper (the path set in Settings, else swww or
// hyprpaper) and asks matugen for the same roles.
Singleton {
    id: root

    property color color: "#7cc8d4"
    property bool ready: false
    property string source: ""
    readonly property bool wanted: Settings.o.colorMode === "wallpaper" || Settings.o.accent === "wallpaper" || Settings.o.skyBranch === "wallpaper"
    // role (camelCase, as Ryoku writes them) → "#rrggbb"
    property var roles: ({})
    readonly property bool fromRyoku: ryokuColors.loaded && (root.ryokuRoles.primary ?? "") !== ""
    property var ryokuRoles: ({})

    // The wallpaper itself. Ryoku writes its path down on every change.
    readonly property string picture: Settings.o.wallMotion && Settings.o.wallMotionPath !== "" ? Settings.o.wallMotionPath : root.ryokuPicture !== "" ? root.ryokuPicture : Settings.o.wallpaper !== "" ? Settings.o.wallpaper : root.source
    property string ryokuPicture: ""
    // Colours taken from it by hand (settings/WallDropper.qml), kept with the
    // wallpaper they came from: { main, metal, plate }. What is not there is
    // chosen by itself, so a new wallpaper starts out automatic.
    readonly property var picks: Settings.o.wallPicks?.[root.picture] ?? ({})
    function choose(role, hex) {
        const all = Object.assign({}, Settings.o.wallPicks ?? {}), one = Object.assign({}, all[root.picture] ?? {});
        if (hex === "")
            delete one[role];
        else
            one[role] = hex;
        // The latest at the end; only so many are remembered.
        delete all[root.picture];
        if (Object.keys(one).length > 0)
            all[root.picture] = one;
        for (const old of Object.keys(all).slice(0, -80))
            delete all[old];
        Settings.o.wallPicks = all;
    }
    function forget() {
        const all = Object.assign({}, Settings.o.wallPicks ?? {});
        delete all[root.picture];
        Settings.o.wallPicks = all;
    }

    FileView {
        id: ryokuWall
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/ryoku-wallpaper"
        watchChanges: true
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.ryokuPicture = String(ryokuWall.text() || "").trim()
    }
    FileView {
        id: ryokuColors
        path: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/ryoku/colors.json"
        watchChanges: true
        // The lock screen is painted once: the colours have to be there first.
        blockLoading: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.readRyoku()
    }
    function readRyoku() {
        try {
            root.ryokuRoles = JSON.parse(ryokuColors.text() || "{}") ?? {};
        } catch (e) {
            root.ryokuRoles = {};
        }
        if (root.fromRyoku) {
            root.roles = root.ryokuRoles;
            root.color = root.ryokuRoles.primary;
            root.ready = true;
        }
    }
    // matugen names its roles in snake_case: on_surface → onSurface.
    function camel(key) {
        return String(key).replace(/_([a-z])/g, (m, c) => c.toUpperCase());
    }

    function refresh() {
        if (!root.wanted || root.fromRyoku)
            return;
        if (Settings.o.wallMotion && Settings.o.wallMotionPath !== "") {
            root.pick(Settings.o.wallMotionPath);
            return;
        }
        if (Settings.o.wallpaper !== "") {
            root.pick(Settings.o.wallpaper);
            return;
        }
        // swww (or awww) on any compositor, plus whatever the compositor's
        // own backend knows (hyprpaper under Hyprland).
        const probes = ["(swww query 2>/dev/null || awww query 2>/dev/null) | sed -n 's/.*image: //p' | head -n1"];
        if (ShellState.wallpaperProbe !== "")
            probes.push(ShellState.wallpaperProbe);
        finder.run(["sh", "-c", probes.map(p => "(" + p + ")").join(" ; ")], text => {
            const path = String(text).split("\n").map(s => s.trim()).find(s => s.startsWith("/")) ?? "";
            if (path !== "")
                root.pick(path);
        });
    }

    function pick(path) {
        if (path === root.source && root.ready)
            return;
        root.source = path;
        matugen.run(["matugen", "image", path, "--json", "hex", "--dry-run"], text => {
            try {
                const data = JSON.parse(text);
                const colors = data.colors ?? {};
                // matugen 2+: colors.primary.dark ; older: colors.dark.primary
                const hex = colors.primary?.dark?.color ?? colors.primary?.dark ?? colors.dark?.primary ?? "";
                const roles = {};
                const flat = colors.dark && typeof colors.dark === "object" && !colors.dark.color ? colors.dark : null;
                for (const key of Object.keys(flat ?? colors)) {
                    const v = flat ? flat[key] : (colors[key]?.dark?.color ?? colors[key]?.dark);
                    if (/^#[0-9a-fA-F]{6}$/.test(String(v)))
                        roles[root.camel(key)] = String(v);
                }
                if (/^#[0-9a-fA-F]{6}$/.test(String(hex))) {
                    root.roles = roles;
                    root.color = hex;
                    root.ready = true;
                }
            } catch (e) {
                root.ready = false;
            }
        });
    }

    onWantedChanged: refresh()
    Component.onCompleted: refresh()

    Connections {
        target: Settings.o
        function onWallpaperChanged() {
            root.ready = false;
            root.refresh();
        }
        function onWallMotionChanged() {
            root.ready = false;
            root.refresh();
        }
        function onWallMotionPathChanged() {
            root.ready = false;
            root.refresh();
        }
    }

    // swww, awww and hyprpaper say nothing when the wallpaper changes, so
    // ask once a minute, only when SparkFrost has to find it itself (not in
    // Ryoku, not with a picture set in Settings) and someone sees the result.
    readonly property bool probing: root.wanted && !root.fromRyoku && Settings.o.wallpaper === "" && !(Settings.o.wallMotion && Settings.o.wallMotionPath !== "")
    readonly property bool unseen: ShellState.quiet || AmbientClock.resting
    onUnseenChanged: if (!root.unseen && root.probing)
        root.refresh()
    Timer {
        interval: 60000
        repeat: true
        running: root.probing && !root.unseen
        onTriggered: root.refresh()
    }

    Cmd {
        id: finder
    }
    Cmd {
        id: matugen
    }
}

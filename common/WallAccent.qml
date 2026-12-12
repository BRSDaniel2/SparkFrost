pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// "From wallpaper" accent: finds the current wallpaper (the path set in
// Settings, else swww or hyprpaper) and asks matugen for its primary color.
Singleton {
    id: root

    property color color: "#7cc8d4"
    property bool ready: false
    property string source: ""
    readonly property bool wanted: Settings.o.accent === "wallpaper"

    function refresh() {
        if (!root.wanted)
            return;
        if (Settings.o.wallMotion && Settings.o.wallMotionPath !== "") {
            root.pick(Settings.o.wallMotionPath);
            return;
        }
        if (Settings.o.wallpaper !== "") {
            root.pick(Settings.o.wallpaper);
            return;
        }
        finder.run(["sh", "-c", "(swww query 2>/dev/null | sed -n 's/.*image: //p' | head -n1) ; (hyprctl hyprpaper listactive 2>/dev/null | sed -n 's/^[^=]*= *//p' | head -n1)"], text => {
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
                if (/^#[0-9a-fA-F]{6}$/.test(String(hex))) {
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

    Timer {
        interval: 60000
        repeat: true
        running: root.wanted && !ShellState.quiet
        onTriggered: root.refresh()
    }

    Cmd {
        id: finder
    }
    Cmd {
        id: matugen
    }
}

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common
import qs.services

// Live spectrum from cava, 16 bands, 0..1. Runs only while music plays and
// something on screen draws it.
Singleton {
    id: root

    property var levels: []
    property bool available: true
    property int watchers: 0
    readonly property bool wanted: Media.playing && (Settings.o.reaction !== "off" || root.watchers > 0)

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
    }

    readonly property string config: ["[general]", "framerate = 60", "bars = 16", "autosens = 1", "[output]", "method = raw", "raw_target = /dev/stdout", "data_format = ascii", "ascii_max_range = 1000", "channels = mono", "mono_option = average", "[smoothing]", "noise_reduction = 30"].join("\n")

    Process {
        id: proc
        running: root.wanted && root.available
        command: ["sh", "-c", "command -v cava >/dev/null || exit 127; f=\"${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-cava.conf\"; printf '%s\\n' \"$1\" > \"$f\" && exec cava -p \"$f\"", "sh", root.config]
        stdout: SplitParser {
            onRead: data => {
                const out = [];
                for (const p of data.split(";")) {
                    if (p === "")
                        continue;
                    const v = Number(p);
                    if (isFinite(v))
                        out.push(Math.min(1, v / 1000));
                }
                if (out.length > 0)
                    root.levels = out;
            }
        }
        onExited: (exitCode, exitStatus) => {
            root.levels = [];
            if (exitCode === 127)
                root.available = false;
        }
    }
}

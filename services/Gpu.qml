pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// GPU readings. NVIDIA through one long-lived nvidia-smi in loop mode, AMD
// through sysfs. Read only while something on screen shows them.
Singleton {
    id: root

    property string vendor: ""      // "nvidia" | "amd" | ""
    property string name: ""
    property real util: 0           // 0..1
    property real temp: 0
    property real tempLimit: 90
    property real memUsed: 0        // MiB
    property real memTotal: 0       // MiB
    property real clock: 0          // MHz
    property real power: 0          // W
    property real powerLimit: 0     // W
    property real fan: -1           // %
    property string pstate: ""
    property string driver: ""
    property string amdPath: ""
    readonly property bool available: root.vendor !== ""

    property int watchers: 0
    readonly property bool slow: ShellState.quiet && root.watchers === 0
    readonly property bool active: !ShellState.retired && root.available && (root.watchers > 0 || Settings.o.statGpu || Settings.o.tempSensor === "gpu") && !(root.slow && Settings.o.gameStats === "off")

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
    }

    function num(v, fallback) {
        const n = parseFloat(v);
        return isFinite(n) ? n : fallback;
    }

    function parseNvidia(line) {
        const f = String(line).split(",").map(s => s.trim());
        if (f.length < 11)
            return;
        root.name = f[0];
        root.util = root.num(f[1], 0) / 100;
        root.temp = root.num(f[2], 0);
        root.memUsed = root.num(f[3], 0);
        root.memTotal = root.num(f[4], 0);
        root.clock = root.num(f[5], 0);
        root.power = root.num(f[6], 0);
        root.powerLimit = root.num(f[7], 0);
        root.fan = root.num(f[8], -1);
        root.pstate = f[9];
        root.driver = f[10];
    }

    function pollAmd() {
        query.run(["sh", "-c", `d="${root.amdPath}"; cat "$d/gpu_busy_percent" "$d"/hwmon/hwmon*/temp1_input "$d/mem_info_vram_used" "$d/mem_info_vram_total" 2>/dev/null`], text => {
            const v = String(text).trim().split("\n").map(Number);
            root.util = (v[0] ?? 0) / 100;
            root.temp = (v[1] ?? 0) / 1000;
            root.memUsed = (v[2] ?? 0) / 1048576;
            root.memTotal = (v[3] ?? 0) / 1048576;
        });
    }

    // NVIDIA: one nvidia-smi that opens the driver once and prints a line
    // every two seconds, instead of a new process and a new driver session
    // for every reading. It stops when nothing shows GPU data.
    readonly property bool nvWanted: root.active && root.vendor === "nvidia"
    onNvWantedChanged: nvLoop.running = root.nvWanted
    // A new period needs a new loop: stop it, the retry below starts it.
    onSlowChanged: {
        if (nvLoop.running)
            nvLoop.running = false;
    }

    Process {
        id: nvLoop
        command: ["nvidia-smi", "--query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total,clocks.gr,power.draw,power.limit,fan.speed,pstate,driver_version", "--format=csv,noheader,nounits", "-l", root.slow ? "10" : "2"]
        stdout: SplitParser {
            onRead: line => root.parseNvidia(line)
        }
        onExited: {
            if (root.nvWanted)
                nvRetry.restart();
        }
    }

    // If the driver drops the loop, try again a little later.
    Timer {
        id: nvRetry
        interval: 5000
        onTriggered: {
            if (root.nvWanted && !nvLoop.running)
                nvLoop.running = true;
        }
    }

    Cmd {
        id: query
    }
    Cmd {
        id: detect
    }

    Timer {
        // Every 10 s in game mode and while nobody sees the bar.
        interval: root.slow || (AmbientClock.resting && root.watchers === 0) ? 10000 : 2000
        repeat: true
        running: root.active && root.vendor === "amd"
        triggeredOnStart: true
        onTriggered: root.pollAmd()
    }

    Component.onCompleted: detect.run(["sh", "-c", "if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then echo nvidia; else for d in /sys/class/drm/card*/device; do if [ -f \"$d/gpu_busy_percent\" ]; then echo \"amd $d\"; break; fi; done; fi"], text => {
        const line = String(text).trim();
        if (line === "nvidia") {
            root.vendor = "nvidia";
            // The slowdown temperature is the meaningful limit for the meter.
            namer.run(["nvidia-smi", "-q", "-d", "TEMPERATURE"], t => {
                const m = String(t).match(/GPU Slowdown Temp\s*:\s*(\d+)/);
                if (m)
                    root.tempLimit = Number(m[1]);
            });
        } else if (line.startsWith("amd ")) {
            root.vendor = "amd";
            root.amdPath = line.slice(4);
            root.name = "AMD GPU";
            namer.run(["sh", "-c", "lspci 2>/dev/null | grep -iE 'vga|3d|display' | grep -i amd | head -n1 | sed 's/.*: //'"], t => {
                if (String(t).trim() !== "")
                    root.name = String(t).trim();
            });
        }
    })

    Cmd {
        id: namer
    }
}

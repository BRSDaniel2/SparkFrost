pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// 10-band equalizer as a PipeWire filter-chain sink ("SparkFrost EQ").
// While it is on, a small PipeWire instance runs the filter, the system
// output becomes the EQ sink, and the EQ plays into the real speakers.
// Gains change live through pw-cli; turning it off restores the old output.
Singleton {
    id: root

    readonly property bool active: Settings.o.eqEnabled
    readonly property list<real> gains: Settings.o.eqGains
    property bool running: false
    property bool failed: false
    property string target: ""
    property int nodeId: -1

    function setEnabled(on) {
        if (on === Settings.o.eqEnabled)
            return;
        if (on) {
            root.failed = false;
            current.run(["pactl", "get-default-sink"], text => {
                const sink = String(text).trim();
                root.target = sink.startsWith("effect_input.sparkfrost") ? Settings.o.eqRestoreSink : sink;
                Settings.o.eqRestoreSink = root.target;
                Settings.o.eqEnabled = true;
            });
        } else {
            Settings.o.eqEnabled = false;
            if (Settings.o.eqRestoreSink !== "")
                Quickshell.execDetached(["pactl", "set-default-sink", Settings.o.eqRestoreSink]);
        }
    }

    function setGain(band, value) {
        const g = Array.from(Settings.o.eqGains);
        g[band] = Math.round(value * 2) / 2;
        Settings.o.eqGains = g;
        Settings.o.eqPreset = "custom";
    }

    function applyPreset(name) {
        const p = Settings.eqPresets[name];
        if (!p)
            return;
        Settings.o.eqGains = p.slice();
        Settings.o.eqPreset = name;
    }

    function band(i, freq, gain) {
        const label = i === 0 ? "bq_lowshelf" : (i === 9 ? "bq_highshelf" : "bq_peaking");
        const q = (i === 0 || i === 9) ? 0.7 : 1.0;
        return `{ type = builtin name = eq_band_${i + 1} label = ${label} control = { "Freq" = ${freq.toFixed(1)} "Q" = ${q.toFixed(2)} "Gain" = ${Number(gain).toFixed(2)} } }`;
    }

    readonly property string config: {
        const f = Settings.eqFrequencies;
        const g = Settings.o.eqGains;
        const nodes = [], links = [];
        for (let i = 0; i < 10; i++) {
            nodes.push(root.band(i, f[i], g[i] ?? 0));
            if (i > 0)
                links.push(`{ output = "eq_band_${i}:Out" input = "eq_band_${i + 1}:In" }`);
        }
        const target = root.target !== "" ? `target.object = "${root.target}"` : "";
        return `context.properties = { log.level = 0 }
context.spa-libs = { audio.convert.* = audioconvert/libspa-audioconvert support.* = support/libspa-support }
context.modules = [
  { name = libpipewire-module-rt flags = [ ifexists nofail ] }
  { name = libpipewire-module-protocol-native }
  { name = libpipewire-module-client-node }
  { name = libpipewire-module-adapter }
  { name = libpipewire-module-filter-chain
    args = {
      node.description = "SparkFrost EQ"
      media.name = "SparkFrost EQ"
      filter.graph = {
        nodes = [ ${nodes.join("\n          ")} ]
        links = [ ${links.join(" ")} ]
      }
      audio.channels = 2
      audio.position = [ FL FR ]
      capture.props = { node.name = "effect_input.sparkfrost_eq" media.class = Audio/Sink }
      playback.props = { node.name = "effect_output.sparkfrost_eq" node.passive = true ${target} }
    }
  }
]
`;
    }

    // Gains go to the running filter without restarting it.
    function pushGains() {
        if (!root.running || root.nodeId < 0)
            return;
        const g = Settings.o.eqGains;
        const params = [];
        for (let i = 0; i < 10; i++)
            params.push(`"eq_band_${i + 1}:Gain" ${Number(g[i] ?? 0).toFixed(2)}`);
        Quickshell.execDetached(["pw-cli", "s", String(root.nodeId), "Props", `{ params = [ ${params.join(" ")} ] }`]);
    }

    function findNode() {
        lookup.run(["sh", "-c", "pw-cli ls Node | awk '/^\\s*id [0-9]+,/{id=$2} /node.name = \"effect_input.sparkfrost_eq\"/{gsub(\",\",\"\",id); print id; exit}'"], text => {
            const id = parseInt(String(text).trim());
            root.nodeId = isFinite(id) ? id : -1;
            if (root.nodeId >= 0) {
                Quickshell.execDetached(["pactl", "set-default-sink", "effect_input.sparkfrost_eq"]);
                root.pushGains();
            } else if (attempts.count++ < 10) {
                attempts.restart();
            } else {
                root.failed = true;
            }
        });
    }

    onGainsChanged: debounce.restart()

    Timer {
        id: debounce
        interval: 80
        onTriggered: root.pushGains()
    }

    Timer {
        id: attempts
        property int count: 0
        interval: 300
        onTriggered: root.findNode()
    }

    Cmd {
        id: current
    }
    Cmd {
        id: lookup
    }

    Process {
        id: chain
        running: root.active
        command: ["sh", "-c", "f=\"${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.conf\"; printf '%s' \"$1\" > \"$f\" && exec pipewire -c \"$f\"", "sh", root.config]
        onRunningChanged: {
            root.running = running;
            if (running) {
                attempts.count = 0;
                attempts.restart();
            } else {
                root.nodeId = -1;
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (root.active && exitCode !== 0)
                root.failed = true;
        }
    }

    Component.onCompleted: {
        // A crash while the EQ was on leaves the output pointing at it.
        if (Settings.o.eqEnabled && Settings.o.eqRestoreSink !== "")
            root.target = Settings.o.eqRestoreSink;
    }
}

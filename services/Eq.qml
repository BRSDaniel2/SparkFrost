pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "EqPresets.js" as Presets
import "../common"

// 10-band equalizer as a PipeWire filter-chain sink ("SparkFrost EQ").
// While it is on, a small PipeWire instance runs the filter, the system
// output becomes the EQ sink, and the EQ plays into the device that was the
// output before. Gains change live through pw-cli; turning it off restores
// the old output. The EQ's node and the default output go through
// Quickshell's PipeWire binding, so no command output is parsed.
//
// A pre-amp in front of the bands takes away as much as the largest boost,
// so lifting the footsteps never makes a gunshot clip. "custom" is your own
// curve: moving a band starts it from what you hear, and it stays yours when
// you try other presets.
Singleton {
    id: root

    readonly property bool active: Settings.o.eqEnabled
    readonly property list<real> gains: Settings.o.eqGains
    property bool running: false
    property bool failed: false
    property string target: ""
    readonly property string sinkName: "effect_input.sparkfrost_eq"
    readonly property var node: root.running ? (Pipewire.nodes.values.find(n => n.name === root.sinkName) ?? null) : null
    readonly property int nodeId: root.node?.id ?? -1

    function sinkNamed(name) {
        return Pipewire.nodes.values.find(n => n.name === name && n.isSink && !n.isStream) ?? null;
    }

    function setEnabled(on) {
        if (on === Settings.o.eqEnabled)
            return;
        if (on) {
            root.failed = false;
            const sink = Pipewire.defaultAudioSink?.name ?? "";
            root.target = sink.startsWith("effect_input.sparkfrost") ? Settings.o.eqRestoreSink : sink;
            Settings.o.eqRestoreSink = root.target;
            Settings.o.eqEnabled = true;
        } else {
            Settings.o.eqEnabled = false;
            root.restore();
        }
    }

    // Back to the output the EQ was playing into.
    function restore() {
        const name = Settings.o.eqRestoreSink;
        if (name === "")
            return;
        const n = root.sinkNamed(name);
        if (n)
            Pipewire.preferredDefaultAudioSink = n;
        else
            Quickshell.execDetached(["pactl", "set-default-sink", name]);
    }

    function setGain(band, value) {
        const g = Array.from(Settings.o.eqGains);
        g[band] = Math.round(value * 2) / 2;
        Settings.o.eqGains = g;
        Settings.o.eqCustom = g.slice();
        Settings.o.eqPreset = "custom";
    }

    function applyPreset(name) {
        const p = Presets.byKey(name);
        if (!p)
            return;
        const gains = p.key === "custom" ? Array.from(Settings.o.eqCustom) : p.gains;
        Settings.o.eqGains = gains.slice();
        Settings.o.eqPreset = name;
    }

    // Your curve back to flat.
    function resetCustom() {
        Settings.o.eqCustom = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
        if (Settings.o.eqPreset === "custom")
            Settings.o.eqGains = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
    }

    readonly property real preampDb: Presets.preampDb(Settings.o.eqGains)
    function preampLinear() {
        return Math.pow(10, root.preampDb / 20);
    }

    function band(i, freq, gain) {
        const label = i === 0 ? "bq_lowshelf" : (i === 9 ? "bq_highshelf" : "bq_peaking");
        const q = (i === 0 || i === 9) ? 0.7 : 1.0;
        return `{ type = builtin name = eq_band_${i + 1} label = ${label} control = { "Freq" = ${freq.toFixed(1)} "Q" = ${q.toFixed(2)} "Gain" = ${Number(gain).toFixed(2)} } }`;
    }

    readonly property string config: {
        const f = Presets.frequencies;
        const g = Settings.o.eqGains;
        const nodes = [`{ type = builtin name = eq_pre label = mixer control = { "Gain 1" = ${root.preampLinear().toFixed(4)} } }`];
        const links = [`{ output = "eq_pre:Out" input = "eq_band_1:In" }`];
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
        inputs = [ "eq_pre:In 1" ]
        outputs = [ "eq_band_10:Out" ]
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

    // Gains go to the running filter without restarting it, and a change
    // glides there instead of jumping: steps of at most 0.75 dB every 20 ms
    // with an eased start and end (a jump of many dB in a biquad is heard as
    // a click or a thump), so a whole preset arrives in a few hundred ms.
    // The pre-amp follows each step. Small changes (a band dragged by half
    // a dB) go in one step.
    property var heard: null
    property var rampFrom: []
    property var rampTo: []
    property int rampStep: 0
    property int rampSteps: 1

    function pushGains() {
        if (!root.running || root.nodeId < 0)
            return;
        const to = Array.from(Settings.o.eqGains).map(v => Number(v) || 0);
        const from = root.heard ?? to;
        let big = 0;
        for (let i = 0; i < 10; i++)
            big = Math.max(big, Math.abs(to[i] - (from[i] ?? 0)));
        root.rampFrom = from.slice();
        root.rampTo = to;
        root.rampSteps = Theme.k > 0 ? Math.max(1, Math.min(30, Math.ceil(big / 0.75))) : 1;
        root.rampStep = 0;
        ramp.restart();
    }
    function send(g) {
        root.heard = g;
        const params = [`"eq_pre:Gain 1" ${Math.pow(10, Presets.preampDb(g) / 20).toFixed(4)}`];
        for (let i = 0; i < 10; i++)
            params.push(`"eq_band_${i + 1}:Gain" ${Number(g[i] ?? 0).toFixed(2)}`);
        const line = `{ params = [ ${params.join(" ")} ] }`;
        if (cli.running)
            cli.write(`set-param ${root.nodeId} Props ${line}\n`);
        else
            Quickshell.execDetached(["pw-cli", "s", String(root.nodeId), "Props", line]);
    }

    Timer {
        id: ramp
        interval: 20
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.rampStep++;
            const t = Math.min(1, root.rampStep / root.rampSteps), e = t * t * (3 - 2 * t);
            const g = [];
            for (let i = 0; i < 10; i++) {
                const a = root.rampFrom[i] ?? 0, b = root.rampTo[i] ?? 0;
                g.push(a + (b - a) * e);
            }
            root.send(g);
            if (root.rampStep >= root.rampSteps)
                ramp.stop();
        }
    }
    // One pw-cli for every step, fed on its input.
    Process {
        id: cli
        command: ["pw-cli"]
        stdinEnabled: true
        running: root.running
    }

    // The filter is up: make it the output and give it the current gains.
    // On a new node only: the binding above runs again whenever PipeWire's
    // node list changes (a program starts or stops), with the same node.
    onNodeIdChanged: {
        if (root.nodeId < 0)
            return;
        watchdog.stop();
        root.failed = false;
        Pipewire.preferredDefaultAudioSink = root.node;
        // It started with the current gains in its config.
        root.heard = Array.from(Settings.o.eqGains).map(v => Number(v) || 0);
        root.pushGains();
    }

    onGainsChanged: debounce.restart()

    Timer {
        id: debounce
        interval: 80
        onTriggered: root.pushGains()
    }

    // No EQ node a few seconds after the start: the filter did not load.
    Timer {
        id: watchdog
        interval: 4000
        onTriggered: {
            if (root.running && !root.node)
                root.failed = true;
        }
    }

    Process {
        id: chain
        running: root.active
        command: ["sh", "-c", "f=\"${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.conf\"; printf '%s' \"$1\" > \"$f\" && exec pipewire -c \"$f\"", "sh", root.config]
        onRunningChanged: {
            root.running = running;
            if (running)
                watchdog.restart();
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

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Temperatures from lm_sensors (`sensors -j`), plus the GPU from Gpu.
Singleton {
    id: root

    property real cpu: 0
    property real cpuLimit: 95
    property string cpuLabel: ""
    property var drives: []         // [{ name, value, limit }]
    property bool available: true

    property int watchers: 0
    readonly property bool active: root.watchers > 0 || Settings.o.statTemp

    // The reading the bar shows, picked in Settings: cpu | gpu | nvme
    readonly property real barValue: {
        const s = Settings.o.tempSensor;
        if (s === "gpu" && Gpu.available)
            return Gpu.temp;
        if (s === "nvme" && root.drives.length > 0)
            return root.drives[0].value;
        return root.cpu;
    }
    readonly property real barLimit: {
        const s = Settings.o.tempSensor;
        if (s === "gpu" && Gpu.available)
            return Gpu.tempLimit;
        if (s === "nvme" && root.drives.length > 0)
            return root.drives[0].limit;
        return root.cpuLimit;
    }

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        Gpu.watch(on);
    }

    function firstTemp(feature) {
        for (const k in feature) {
            if (/^temp\d+_input$/.test(k))
                return feature[k];
        }
        return NaN;
    }
    function tempField(feature, suffix) {
        for (const k in feature) {
            if (new RegExp("^temp\\d+_" + suffix + "$").test(k))
                return feature[k];
        }
        return NaN;
    }

    function parse(text) {
        let data;
        try {
            data = JSON.parse(text);
        } catch (e) {
            root.available = false;
            return;
        }
        root.available = true;
        const drives = [];
        let nvmeIndex = 0;
        for (const chip in data) {
            const c = data[chip];
            if (/^(k10temp|zenpower)/.test(chip)) {
                const f = c["Tctl"] ?? c["Tdie"] ?? c["Tccd1"];
                if (f) {
                    root.cpu = root.firstTemp(f);
                    root.cpuLimit = 95;
                    root.cpuLabel = "Tctl";
                }
            } else if (/^coretemp/.test(chip)) {
                const f = c["Package id 0"];
                if (f) {
                    root.cpu = root.firstTemp(f);
                    const crit = root.tempField(f, "crit");
                    root.cpuLimit = isFinite(crit) ? crit : 100;
                    root.cpuLabel = "Package";
                }
            } else if (/^nvme/.test(chip)) {
                const f = c["Composite"];
                if (f) {
                    const crit = root.tempField(f, "crit");
                    const max = root.tempField(f, "max");
                    drives.push({
                        name: "NVMe" + (nvmeIndex > 0 ? " " + (nvmeIndex + 1) : ""),
                        value: root.firstTemp(f),
                        limit: isFinite(crit) && crit > 0 && crit < 200 ? crit : (isFinite(max) && max > 0 && max < 200 ? max : 80)
                    });
                    nvmeIndex++;
                }
            } else if (/^drivetemp/.test(chip)) {
                const f = c[Object.keys(c).find(k => typeof c[k] === "object")];
                if (f)
                    drives.push({
                        name: "SATA",
                        value: root.firstTemp(f),
                        limit: 60
                    });
            }
        }
        root.drives = drives;
    }

    Cmd {
        id: sensors
    }

    readonly property bool slow: ShellState.quiet && root.watchers === 0
    Timer {
        interval: root.slow ? 10000 : 2000
        repeat: true
        running: root.active && !(root.slow && Settings.o.gameStats === "off")
        triggeredOnStart: true
        onTriggered: sensors.run(["sensors", "-j"], text => root.parse(text))
    }
}

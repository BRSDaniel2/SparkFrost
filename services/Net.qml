pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

// NetworkManager state through nmcli, link speed from sysfs, DNS presets and
// a small speed test against Cloudflare.
Singleton {
    id: root

    property string device: ""
    property string type: ""        // "ethernet" | "wifi" | ""
    property string connection: ""
    property bool connected: false
    property string ip: ""
    property string gateway: ""
    property string ssid: ""
    property int signal: 0
    property int linkSpeed: 0       // Mbit/s
    property bool wifiEnabled: true
    // A Wi-Fi card exists (a desktop on a cable often has none).
    property bool hasWifi: false
    // Tunnels that are up: Tailscale, WireGuard, VPNs. Names only.
    property var vpns: []
    property string dnsProvider: "dhcp"   // dhcp | cloudflare | google | quad9 | custom
    property string dnsServers: ""

    property bool testing: false
    property string testStep: ""    // ping | down | up | done | error
    property real ping: 0           // ms
    property real down: 0           // Mbit/s
    property real up: 0             // Mbit/s

    property int watchers: 0
    readonly property var dnsPresets: ({
            "cloudflare": "1.1.1.1 1.0.0.1",
            "google": "8.8.8.8 8.8.4.4",
            "quad9": "9.9.9.9 149.112.112.112"
        })

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        if (on)
            root.refresh();
    }

    // nmcli -t escapes ':' inside values as '\:'
    function fields(line) {
        const out = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const c = line[i];
            if (c === "\\" && i + 1 < line.length) {
                cur += line[++i];
            } else if (c === ":") {
                out.push(cur);
                cur = "";
            } else {
                cur += c;
            }
        }
        out.push(cur);
        return out;
    }

    function refresh() {
        devices.run(["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device"], text => {
            let found = null, wifiCard = false;
            const tunnels = [];
            for (const line of String(text).split("\n")) {
                const f = root.fields(line);
                if (f.length >= 4 && /^(tun|wireguard|vpn)$/.test(f[1]) && f[2].startsWith("connected"))
                    tunnels.push(f[0]);
                if (f.length >= 2 && f[1] === "wifi")
                    wifiCard = true;
                if (f.length < 4 || !/^(ethernet|wifi)$/.test(f[1]))
                    continue;
                if (f[2].startsWith("connected") && (!found || (found.type === "wifi" && f[1] === "ethernet")))
                    found = {
                        dev: f[0],
                        type: f[1],
                        conn: f[3]
                    };
            }
            root.hasWifi = wifiCard;
            root.vpns = tunnels;
            root.connected = found !== null;
            root.device = found?.dev ?? "";
            root.type = found?.type ?? "";
            root.connection = found?.conn ?? "";
            if (found)
                root.details();
        });
        radio.run(["nmcli", "radio", "wifi"], text => root.wifiEnabled = String(text).trim() === "enabled");
    }

    function details() {
        info.run(["nmcli", "-t", "-f", "IP4.ADDRESS,IP4.GATEWAY", "device", "show", root.device], text => {
            for (const line of String(text).split("\n")) {
                const f = root.fields(line);
                if (f[0] === "IP4.ADDRESS[1]")
                    root.ip = (f[1] ?? "").split("/")[0];
                if (f[0] === "IP4.GATEWAY")
                    root.gateway = f[1] ?? "";
            }
        });
        speedFile.path = "/sys/class/net/" + root.device + "/speed";
        speedFile.reload();
        const s = Number(speedFile.text().trim());
        root.linkSpeed = s > 0 ? s : 0;
        if (root.type === "wifi") {
            wifi.run(["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,RATE", "device", "wifi", "list", "--rescan", "no"], text => {
                for (const line of String(text).split("\n")) {
                    const f = root.fields(line);
                    if (f[0] === "*") {
                        root.ssid = f[1];
                        root.signal = Number(f[2]);
                        root.linkSpeed = parseInt(f[3]) || root.linkSpeed;
                    }
                }
            });
        }
        dns.run(["nmcli", "-t", "-f", "ipv4.dns,ipv4.ignore-auto-dns", "connection", "show", root.connection], text => {
            let servers = "", ignore = false;
            for (const line of String(text).split("\n")) {
                const f = root.fields(line);
                if (f[0] === "ipv4.dns")
                    servers = (f[1] ?? "").split(",").join(" ").trim();
                if (f[0] === "ipv4.ignore-auto-dns")
                    ignore = f[1] === "yes";
            }
            root.dnsServers = servers;
            if (!ignore || servers === "")
                root.dnsProvider = "dhcp";
            else {
                const hit = Object.keys(root.dnsPresets).find(k => root.dnsPresets[k] === servers);
                root.dnsProvider = hit ?? "custom";
            }
        });
    }

    // provider: dhcp | cloudflare | google | quad9 | custom (with servers)
    function setDns(provider, custom) {
        if (root.connection === "")
            return;
        const servers = provider === "custom" ? String(custom ?? "").trim() : (root.dnsPresets[provider] ?? "");
        const args = provider === "dhcp" ? ["nmcli", "connection", "modify", root.connection, "ipv4.dns", "", "ipv4.ignore-auto-dns", "no"] : ["nmcli", "connection", "modify", root.connection, "ipv4.dns", servers, "ipv4.ignore-auto-dns", "yes"];
        apply.run(args, () => reapply.run(["nmcli", "device", "reapply", root.device], () => root.details()));
    }

    function setWifi(on) {
        radio.run(["nmcli", "radio", "wifi", on ? "on" : "off"], () => root.refresh());
    }

    function speedTest() {
        if (root.testing)
            return;
        root.testing = true;
        root.ping = 0;
        root.down = 0;
        root.up = 0;
        root.testStep = "ping";
        test.run(["curl", "-s", "-o", "/dev/null", "-w", "%{time_connect}", "https://speed.cloudflare.com/__down?bytes=0"], t => {
            root.ping = Number(t) * 1000;
            root.testStep = "down";
            test.run(["curl", "-s", "-o", "/dev/null", "-w", "%{speed_download}", "--max-time", "15", "https://speed.cloudflare.com/__down?bytes=25000000"], d => {
                root.down = Number(d) * 8 / 1e6;
                root.testStep = "up";
                test.run(["sh", "-c", "head -c 8000000 /dev/zero | curl -s -o /dev/null -w '%{speed_upload}' --max-time 15 --data-binary @- https://speed.cloudflare.com/__up"], u => {
                    root.up = Number(u) * 8 / 1e6;
                    root.testStep = (root.down > 0 || root.up > 0) ? "done" : "error";
                    root.testing = false;
                });
            });
        });
    }

    function openSettings() {
        Quickshell.execDetached(["sh", "-c", "command -v nm-connection-editor >/dev/null && exec nm-connection-editor || exec ${TERMINAL:-kitty} -e nmtui"]);
    }

    Cmd {
        id: devices
    }
    Cmd {
        id: radio
    }
    Cmd {
        id: info
    }
    Cmd {
        id: wifi
    }
    Cmd {
        id: dns
    }
    Cmd {
        id: apply
    }
    Cmd {
        id: reapply
    }
    Cmd {
        id: test
    }
    FileView {
        id: speedFile
        printErrors: false
        // Read on the spot: the path has just changed and reload() alone
        // would still give the old device's speed, or nothing.
        blockAllReads: true
    }

    // NetworkManager says when anything changes (a cable, a network, a
    // VPN); a burst of lines becomes one refresh a moment later.
    Process {
        id: monitor
        command: ["nmcli", "monitor"]
        running: true
        stdout: SplitParser {
            onRead: _ => changed.restart()
        }
        // NetworkManager restarted (or nmcli is missing): listen again a
        // little later, waiting longer each time it ends at once, and stop
        // after eight in a row.
        onExited: {
            const ranFor = Date.now() - root.monitorSince;
            root.monitorWait = ranFor > 60000 ? 5000 : Math.min(300000, root.monitorWait * 2);
            root.monitorFails = ranFor > 60000 ? 0 : root.monitorFails + 1;
            // No NetworkManager here: opening the network panel tries again.
            if (root.monitorFails < 8) {
                relisten.interval = root.monitorWait;
                relisten.restart();
            }
        }
        onRunningChanged: if (monitor.running)
            root.monitorSince = Date.now()
    }
    property real monitorSince: Date.now()
    property int monitorWait: 2500
    property int monitorFails: 0
    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            if (ShellState.openPanel === "network" && !monitor.running && root.monitorFails >= 8) {
                root.monitorFails = 0;
                root.monitorWait = 2500;
                monitor.running = true;
            }
        }
    }
    Timer {
        id: relisten
        onTriggered: {
            monitor.running = true;
            root.refresh();
        }
    }
    Timer {
        id: changed
        interval: 700
        onTriggered: root.refresh()
    }

    // The monitor reports every change of state. Only a Wi-Fi signal moves
    // without a word, so with no panel open just Wi-Fi is asked again, once
    // a minute while someone sees the bar; a panel asks every 5 s.
    Timer {
        interval: root.watchers > 0 ? 5000 : 60000
        repeat: true
        running: root.watchers > 0 || (root.type === "wifi" && !ShellState.quiet && !AmbientClock.resting)
        onTriggered: root.refresh()
    }
    Component.onCompleted: root.refresh()
}

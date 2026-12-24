pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Drives and their mounted filesystems, from lsblk and df.
// Each drive: { name, model, size, kind, short, label, fs, mounts, used,
// total, free, percent, isRoot }. short is "NVMe", "SSD", "HDD" or "USB";
// label the name given to its first filesystem ("Games", "Stocare").
Singleton {
    id: root

    property var drives: []
    property var rootFs: null       // { used, total, free }
    property int watchers: 0

    function watch(on) {
        root.watchers = Math.max(0, root.watchers + (on ? 1 : -1));
        if (on)
            root.refresh();
    }

    function refresh() {
        // BusyBox's df (Alpine) has no --output: the same columns by awk.
        df.run(["sh", "-c", "df -B1 --output=source,target,size,used,avail -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs 2>/dev/null || df -P -k | awk 'NR == 1 || $1 ~ /^\\//{printf \"%s %s %.0f %.0f %.0f\\n\", $1, $6, $2 * 1024, $3 * 1024, $4 * 1024}'"], dfText => {
            lsblk.run(["lsblk", "-J", "-b", "-o", "NAME,PATH,MODEL,SIZE,TYPE,ROTA,TRAN,FSTYPE,LABEL,MOUNTPOINTS"], lsText => root.build(dfText, lsText));
        });
    }

    function build(dfText, lsText) {
        // df: one entry per filesystem source, keeping the first mount (btrfs
        // subvolumes share one source, so they count once).
        const fsBySource = {};
        for (const line of String(dfText).split("\n").slice(1)) {
            const p = line.trim().split(/\s+/);
            if (p.length < 5)
                continue;
            const source = p[0].replace(/\[.*\]$/, "");
            if (!fsBySource[source])
                fsBySource[source] = {
                    target: p[1],
                    total: Number(p[2]),
                    used: Number(p[3]),
                    free: Number(p[4])
                };
            if (p[1] === "/")
                root.rootFs = {
                    total: Number(p[2]),
                    used: Number(p[3]),
                    free: Number(p[4])
                };
        }

        let data;
        try {
            data = JSON.parse(lsText);
        } catch (e) {
            return;
        }
        const out = [];
        for (const disk of data.blockdevices ?? []) {
            if (disk.type !== "disk" || /^(zram|loop|sr)/.test(disk.name))
                continue;
            const fs = [], mounts = [], labels = [];
            let used = 0, total = 0, free = 0, isRoot = false;
            const walk = node => {
                const points = (node.mountpoints ?? []).filter(m => m);
                if (node.fstype && points.length > 0) {
                    if (!fs.includes(node.fstype))
                        fs.push(node.fstype);
                    if (node.label && !labels.includes(node.label))
                        labels.push(node.label);
                    for (const m of points) {
                        mounts.push(m);
                        if (m === "/")
                            isRoot = true;
                    }
                    const f = fsBySource[node.path];
                    if (f) {
                        used += f.used;
                        total += f.total;
                        free += f.free;
                        delete fsBySource[node.path];
                    }
                }
                for (const child of node.children ?? [])
                    walk(child);
            };
            walk(disk);
            const tran = String(disk.tran ?? "").toLowerCase();
            const rota = disk.rota === true || disk.rota === "1" || disk.rota === 1;
            const kind = tran === "nvme" ? "NVMe SSD" : (tran === "usb" ? "USB" : ((tran === "sata" ? "SATA " : "") + (rota ? "HDD" : "SSD")));
            out.push({
                name: disk.name,
                model: String(disk.model ?? "").trim() || disk.name,
                size: Number(disk.size ?? 0),
                kind: kind,
                short: tran === "nvme" ? "NVMe" : (tran === "usb" ? "USB" : (rota ? "HDD" : "SSD")),
                label: labels.length > 0 ? String(labels[0]) : "",
                percent: total > 0 ? used / total * 100 : 0,
                fs: fs.join(" + ").toUpperCase(),
                mounts: mounts.filter((m, i, a) => !m.startsWith("/.") && a.indexOf(m) === i),
                used: used,
                total: total,
                free: free,
                isRoot: isRoot
            });
        }
        out.sort((a, b) => (b.isRoot ? 1 : 0) - (a.isRoot ? 1 : 0));
        root.drives = out;
    }

    Cmd {
        id: df
    }
    Cmd {
        id: lsblk
    }

    // df and lsblk once a minute while the drives are shown and seen; how
    // full a disk is does not change faster than that. Back at the screen,
    // one reading at once.
    readonly property bool unseen: AmbientClock.resting || ShellState.quiet
    onUnseenChanged: if (!root.unseen && root.watchers > 0)
        root.refresh()
    Timer {
        interval: 60000
        repeat: true
        running: root.watchers > 0 && !root.unseen
        onTriggered: root.refresh()
    }
}

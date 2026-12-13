pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Usage at a glance: CPU, temperature, memory, GPU and network throughput.
//   "ruler": bare icons and figures joined by short dotted rules;
//   "pills": each in a capsule with a 2 px border;
//   "bare":  bare icons and figures.
// Figures stay ivory; only a hot reading changes colour, with its own icon.
//
// When the bar is short of room (see BarFit), it gives up in steps: first
// the dotted rules (level 2), then the GPU (3), the temperature (4), the
// memory (6) and the network (8). The processor always stays.
Row {
    id: root

    property var screen: null
    property string look: "ruler"
    property int squeeze: 0

    readonly property int tempLevel: Theme.severity(Thermals.barValue, Thermals.barLimit)
    readonly property var wanted: [Settings.o.statCpu ? "cpu" : "", Settings.o.statTemp && Thermals.barValue > 0 ? "temp" : "", Settings.o.statRam ? "ram" : "", Settings.o.statGpu && Gpu.available ? "gpu" : "", Settings.o.statNet ? "net" : ""].filter(k => k !== "")
    readonly property var shown: root.keysAt(root.squeeze)
    readonly property string lookNow: root.look === "ruler" && root.squeeze >= 2 ? "bare" : root.look
    // Each figure's own width, measured even while it is hidden.
    readonly property var natural: ({
            cpu: cpuEntry.itemW,
            temp: tempEntry.itemW,
            ram: ramEntry.itemW,
            gpu: gpuEntry.itemW,
            net: netEntry.itemW
        })

    function keysAt(level) {
        return root.wanted.filter(k => !(k === "gpu" && level >= 3) && !(k === "temp" && level >= 4) && !(k === "ram" && level >= 6) && !(k === "net" && level >= 8));
    }
    // The width the figures would take at a squeeze level.
    function widthAt(level) {
        const keys = root.keysAt(level);
        const look = root.look === "ruler" && level >= 2 ? "bare" : root.look;
        const gap = look === "pills" ? 8 : (look === "ruler" ? 2 + 16 + 2 : 6);
        let w = 0;
        for (let i = 0; i < keys.length; i++)
            w += root.natural[keys[i]] + (i > 0 ? gap : 0);
        return w;
    }

    spacing: root.lookNow === "pills" ? 8 : (root.lookNow === "ruler" ? 2 : 6)

    Entry {
        id: cpuEntry
        host: root
        key: "cpu"
        panel: "thermals"
        icon: "cpu"
        value: Math.round(Sys.cpu * 100) + "%"
        label: I18n.t("cpu") + " " + value
    }
    Entry {
        id: tempEntry
        host: root
        key: "temp"
        panel: "thermals"
        icon: root.tempLevel === 2 ? "flame" : (root.tempLevel === 1 ? "warning" : "thermometer")
        iconColor: root.tempLevel > 0 ? Theme.severityColor(root.tempLevel) : Theme.gold
        valueColor: root.tempLevel > 0 ? Theme.severityColor(root.tempLevel) : Theme.text1
        value: Math.round(Thermals.barValue) + "°"
        label: I18n.t("temperature") + " " + value
    }
    Entry {
        id: ramEntry
        host: root
        key: "ram"
        panel: "storage"
        icon: "memory"
        value: Math.round(Sys.memRatio * 100) + "%"
        label: I18n.t("memory") + " " + value
    }
    Entry {
        id: gpuEntry
        host: root
        key: "gpu"
        panel: "gpu"
        icon: "gpu"
        value: Math.round(Gpu.util * 100) + "%"
        label: I18n.t("gpu") + " " + value
    }
    Entry {
        id: netEntry
        host: root
        key: "net"
        panel: "network"
        icon: "arrowDown"
        value: Sys.formatRate(Sys.rxRate)
        icon2: "arrowUp"
        value2: Sys.formatRate(Sys.txRate)
        label: I18n.t("network")
    }

    component Entry: Row {
        id: entry

        property var host: null
        property string key: ""
        property string panel: ""
        property string icon: ""
        property string value: ""
        property string icon2: ""
        property string value2: ""
        property color iconColor: Theme.gold
        property color valueColor: Theme.text1
        property string label: ""
        readonly property int place: (entry.host?.shown.indexOf(entry.key) ?? -1)
        readonly property real itemW: entry.host?.look === "pills" ? pill.implicitWidth : item.implicitWidth
        readonly property bool open: ShellState.openPanel === entry.panel && ShellState.panelScreen === entry.host?.screen

        function toggle(x) {
            ShellState.toggle(entry.panel, entry.host?.screen, x);
        }

        visible: entry.place >= 0
        spacing: 2

        Rule {
            visible: entry.host?.lookNow === "ruler" && entry.place > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            color: Theme.alpha(Theme.text1, 0.26)
        }

        Pill {
            id: pill
            visible: entry.host?.look === "pills"
            anchors.verticalCenter: parent.verticalCenter
            icon: entry.icon
            value: entry.value
            iconColor: entry.iconColor
            valueColor: entry.valueColor
            active: entry.open
            label: entry.label
            onClicked: x => entry.toggle(x)

            Icon {
                visible: entry.icon2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: entry.icon2
                size: 14
                color: Theme.gold
            }
            Txt {
                visible: entry.value2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: entry.value2
                weight: Font.Medium
                font.pixelSize: 13
                color: entry.valueColor
            }
        }

        BarItem {
            id: item
            visible: entry.host?.look !== "pills"
            anchors.verticalCenter: parent.verticalCenter
            active: entry.open
            label: entry.label
            onClicked: x => entry.toggle(x)

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: entry.icon
                size: 15
                color: entry.iconColor
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: entry.value
                weight: Font.Medium
                font.pixelSize: 13
                color: entry.open ? Theme.select : entry.valueColor
            }
            Icon {
                visible: entry.icon2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                name: entry.icon2
                size: 15
                color: entry.iconColor
            }
            Txt {
                visible: entry.value2 !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: entry.value2
                weight: Font.Medium
                font.pixelSize: 13
                color: entry.valueColor
            }
        }
    }
}

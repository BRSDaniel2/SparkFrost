pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Usage at a glance: CPU, temperature, memory, GPU and network throughput.
//   "ruler": bare icons and figures joined by short dotted rules;
//   "pills": each in a capsule with a 2 px border;
//   "bare":  bare icons and figures.
// Figures stay ivory; only a hot reading changes colour, with its own icon.
Row {
    id: root

    property var screen: null
    property string look: "ruler"

    readonly property int tempLevel: Theme.severity(Thermals.barValue, Thermals.barLimit)
    readonly property var shown: [Settings.o.statCpu ? "cpu" : "", Settings.o.statTemp && Thermals.barValue > 0 ? "temp" : "", Settings.o.statRam ? "ram" : "", Settings.o.statGpu && Gpu.available ? "gpu" : "", Settings.o.statNet ? "net" : ""].filter(k => k !== "")

    spacing: root.look === "pills" ? 8 : (root.look === "ruler" ? 2 : 6)

    Entry {
        host: root
        key: "cpu"
        panel: "thermals"
        icon: "cpu"
        value: Math.round(Sys.cpu * 100) + "%"
        label: I18n.t("cpu") + " " + value
    }
    Entry {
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
        host: root
        key: "ram"
        panel: "storage"
        icon: "memory"
        value: Math.round(Sys.memRatio * 100) + "%"
        label: I18n.t("memory") + " " + value
    }
    Entry {
        host: root
        key: "gpu"
        panel: "gpu"
        icon: "gpu"
        value: Math.round(Gpu.util * 100) + "%"
        label: I18n.t("gpu") + " " + value
    }
    Entry {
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
        readonly property bool open: ShellState.openPanel === entry.panel && ShellState.panelScreen === entry.host?.screen

        function toggle(x) {
            ShellState.toggle(entry.panel, entry.host?.screen, x);
        }

        visible: entry.place >= 0
        spacing: 2

        Rule {
            visible: entry.host?.look === "ruler" && entry.place > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            color: Theme.alpha(Theme.text1, 0.26)
        }

        Pill {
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

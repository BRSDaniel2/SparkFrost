import QtQuick
import "../common"
import "../services"

// Usage at a glance: CPU, temperature, memory, GPU and network throughput.
// Figures stay in text colors; only a hot reading changes color, and then
// with its own icon.
Island {
    id: root

    property var screen: null
    readonly property int tempLevel: Theme.severity(Thermals.barValue, Thermals.barLimit)

    visible: Settings.o.statCpu || Settings.o.statTemp || Settings.o.statRam || (Settings.o.statGpu && Gpu.available) || Settings.o.statNet
    padLeft: Theme.s1
    padRight: Theme.s1

    Chip {
        visible: Settings.o.statCpu
        anchors.verticalCenter: parent.verticalCenter
        icon: "cpu"
        text: Math.round(Sys.cpu * 100) + "%"
        minTextWidth: 30
        label: I18n.t("cpu") + " " + text
        onClicked: x => ShellState.toggle("thermals", root.screen, x)
    }
    Chip {
        visible: Settings.o.statTemp && Thermals.barValue > 0
        anchors.verticalCenter: parent.verticalCenter
        icon: root.tempLevel === 2 ? "flame" : (root.tempLevel === 1 ? "warning" : "thermometer")
        iconColor: root.tempLevel > 0 ? Theme.severityColor(root.tempLevel) : Theme.text3
        text: Math.round(Thermals.barValue) + "°"
        textColor: root.tempLevel > 0 ? Theme.severityColor(root.tempLevel) : Theme.text2
        minTextWidth: 24
        label: I18n.t("temperature") + " " + text
        onClicked: x => ShellState.toggle("thermals", root.screen, x)
    }
    Chip {
        visible: Settings.o.statRam
        anchors.verticalCenter: parent.verticalCenter
        icon: "memory"
        text: Math.round(Sys.memRatio * 100) + "%"
        minTextWidth: 30
        label: I18n.t("memory") + " " + text
        onClicked: x => ShellState.toggle("storage", root.screen, x)
    }
    Chip {
        visible: Settings.o.statGpu && Gpu.available
        anchors.verticalCenter: parent.verticalCenter
        icon: "gpu"
        text: Math.round(Gpu.util * 100) + "%"
        minTextWidth: 30
        label: I18n.t("gpu") + " " + text
        onClicked: x => ShellState.toggle("gpu", root.screen, x)
    }
    Chip {
        visible: Settings.o.statNet
        anchors.verticalCenter: parent.verticalCenter
        label: I18n.t("network")
        onClicked: x => ShellState.toggle("network", root.screen, x)

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "arrowDown"
            size: 12
            color: Theme.text3
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: 58
            text: Sys.formatRate(Sys.rxRate)
            mono: true
            color: Theme.text2
        }
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "arrowUp"
            size: 12
            color: Theme.text3
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: 58
            text: Sys.formatRate(Sys.txRate)
            mono: true
            color: Theme.text2
        }
    }
}

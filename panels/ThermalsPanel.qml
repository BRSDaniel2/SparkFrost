pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Processor load and every temperature against its own limit.
Column {
    id: root

    spacing: Theme.s4

    Component.onCompleted: Thermals.watch(true)
    Component.onDestruction: Thermals.watch(false)

    PanelHeader {
        width: parent.width
        title: I18n.t("thermals")
    }

    Reveal {
        width: root.width
        order: 1

        MeterRow {
            width: parent.width
            label: I18n.t("cpuLoad")
            value: Math.round(Sys.cpu * 100) + "%"
            ratio: Sys.cpu
        }
    }

    Divider {
        width: parent.width
    }

    Reveal {
        visible: Thermals.cpu > 0
        width: root.width
        order: 2

        MeterRow {
            width: parent.width
            label: I18n.t("cpu") + (Thermals.cpuLabel !== "" ? " · " + Thermals.cpuLabel : "")
            value: Math.round(Thermals.cpu) + " °C"
            note: I18n.t("limit") + " " + Math.round(Thermals.cpuLimit) + " °C"
            ratio: Thermals.cpu / Thermals.cpuLimit
            level: Theme.severity(Thermals.cpu, Thermals.cpuLimit)
        }
    }
    Reveal {
        visible: Gpu.available && Gpu.temp > 0
        width: root.width
        order: 3

        MeterRow {
            width: parent.width
            label: I18n.t("gpu") + (Gpu.name !== "" ? " · " + Gpu.name : "")
            value: Math.round(Gpu.temp) + " °C"
            note: I18n.t("limit") + " " + Math.round(Gpu.tempLimit) + " °C"
            ratio: Gpu.temp / Gpu.tempLimit
            level: Theme.severity(Gpu.temp, Gpu.tempLimit)
        }
    }
    Repeater {
        model: Thermals.drives

        delegate: MeterRow {
            required property var modelData
            width: root.width
            label: modelData.name
            value: Math.round(modelData.value) + " °C"
            note: I18n.t("limit") + " " + Math.round(modelData.limit) + " °C"
            ratio: modelData.value / modelData.limit
            level: Theme.severity(modelData.value, modelData.limit)
        }
    }

    Reveal {
        visible: !Thermals.available
        width: root.width
        order: 4

        Txt {
            width: parent.width
            wrapMode: Text.Wrap
            text: I18n.t("noSensors")
            color: Theme.text3
            font.pixelSize: Theme.fsMeta
        }
    }

    Divider {
        width: parent.width
    }

    Reveal {
        width: root.width
        order: 5

        Item {
            width: parent.width
            height: 32

            Txt {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("barSensor")
                color: Theme.text2
            }
            Seg {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                label: I18n.t("barSensor")
                options: [
                    {
                        label: I18n.t("cpu"),
                        value: "cpu"
                    },
                    {
                        label: I18n.t("gpu"),
                        value: "gpu"
                    },
                    {
                        label: "NVMe",
                        value: "nvme"
                    }
                ]
                current: Settings.o.tempSensor
                onPicked: v => Settings.o.tempSensor = v
            }
        }
    }
}

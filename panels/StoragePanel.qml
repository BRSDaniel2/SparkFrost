pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Memory first, then every drive with its filesystems and free space.
Column {
    id: root

    spacing: Theme.s4

    Component.onCompleted: Storage.watch(true)
    Component.onDestruction: Storage.watch(false)

    PanelHeader {
        width: parent.width
        title: I18n.t("storage")
        note: Storage.drives.length > 0 ? Storage.drives.length + " " + I18n.t("drives") : ""
    }

    // ── Memory
    Reveal {
        width: root.width
        order: 1

        Column {
            width: parent.width
            spacing: Theme.s2

            MeterRow {
                width: parent.width
                label: I18n.t("memory")
                value: Math.round(Sys.memRatio * 100) + "%"
                ratio: Sys.memRatio
            }
            Figures {
                width: parent.width
                used: Sys.memUsed
                free: Sys.memTotal - Sys.memUsed
                total: Sys.memTotal
            }
            Txt {
                visible: Sys.swapTotal > 0
                text: I18n.t("swap") + "  " + Sys.formatBytes(Sys.swapUsed, true) + " / " + Sys.formatBytes(Sys.swapTotal, true)
                mono: true
                color: Theme.text3
            }
        }
    }

    Repeater {
        model: Storage.drives

        delegate: Column {
            id: drive
            required property var modelData
            width: root.width
            spacing: Theme.s2

            Divider {
                width: parent.width
            }

            Item {
                width: parent.width
                height: 20

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.s2

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "drive"
                        size: 16
                        color: Theme.text3
                    }
                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(implicitWidth, root.width - 120)
                        text: drive.modelData.isRoot ? I18n.t("systemDrive") + " · " + drive.modelData.model : drive.modelData.model
                        weight: Font.Medium
                    }
                }
                Txt {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: Sys.formatBytes(drive.modelData.size, false)
                    mono: true
                    color: Theme.text2
                }
            }
            Txt {
                width: parent.width
                text: [drive.modelData.kind, drive.modelData.fs, Privacy.on ? "" : drive.modelData.mounts.join(", ")].filter(s => s !== "").join(" · ")
                mono: true
                color: Theme.text3
            }
            Meter {
                visible: drive.modelData.total > 0
                width: parent.width
                ratio: drive.modelData.total > 0 ? drive.modelData.used / drive.modelData.total : 0
                level: Theme.severity(drive.modelData.used, drive.modelData.total * 1.0)
            }
            Figures {
                visible: drive.modelData.total > 0
                width: parent.width
                used: drive.modelData.used
                free: drive.modelData.free
                total: drive.modelData.total
            }
            Txt {
                visible: drive.modelData.total === 0
                text: I18n.t("notMounted")
                color: Theme.text3
                font.pixelSize: Theme.fsMeta
            }
        }
    }

    component Figures: Row {
        id: figures
        property real used: 0
        property real free: 0
        property real total: 0

        Repeater {
            model: [
                {
                    label: I18n.t("used"),
                    value: figures.used
                },
                {
                    label: I18n.t("free"),
                    value: figures.free
                },
                {
                    label: I18n.t("total"),
                    value: figures.total
                }
            ]

            delegate: Column {
                required property var modelData
                width: figures.width / 3
                spacing: 2

                Txt {
                    text: modelData.label
                    font.pixelSize: Theme.fsMeta
                    color: Theme.text3
                }
                Txt {
                    text: Sys.formatBytes(modelData.value, true)
                    mono: true
                }
            }
        }
    }
}

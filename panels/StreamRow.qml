pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// One program playing sound: its icon and name, what it plays, its own
// volume with a live meter of its sound under the fill, mute, and the device
// it plays on. Choosing a device moves only this program; "Default" lets it
// follow the system's output again. Compact (control center): one line.
Item {
    id: root

    property var stream: null
    property bool compact: false
    property bool expanded: false

    readonly property real volume: root.stream?.audio?.volume ?? 0
    readonly property bool muted: root.stream?.audio?.muted ?? false
    readonly property var route: Mixer.routeOf(root.stream)
    readonly property real peak: tap.item?.peak ?? -1

    implicitHeight: root.compact ? 30 : plate.implicitHeight

    // The meter: PwNodePeakMonitor, loaded on demand.
    Loader {
        id: tap
        active: root.stream !== null && root.visible
        source: Mixer.peakUrl
        onLoaded: item.node = Qt.binding(() => root.stream)
    }

    // ── Compact
    Item {
        visible: root.compact
        anchors.fill: parent

        AppGlyph {
            id: cIcon
            anchors.verticalCenter: parent.verticalCenter
            node: root.stream
            size: 18
            live: root.peak > 0.02 && !root.muted
        }
        Txt {
            id: cName
            x: cIcon.width + 8
            anchors.verticalCenter: parent.verticalCenter
            width: 92
            text: Mixer.appName(root.stream)
            font.pixelSize: 12
            weight: Font.Medium
            color: root.muted ? Theme.text3 : Theme.text1
        }
        Slider {
            x: cName.x + cName.width + 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - 40
            from: 0
            to: 100
            wheelStep: 5
            unit: "%"
            label: Mixer.appName(root.stream)
            value: Math.round(Math.min(1, root.volume) * 100)
            level: root.peak
            muted: root.muted
            onMoved: v => Mixer.setVolume(root.stream, v / 100)
        }
        Txt {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.muted ? "—" : Math.round(root.volume * 100)
            mono: true
            font.pixelSize: 12
            color: Theme.text2
        }
    }

    // ── Full
    ListRow {
        id: plate
        visible: !root.compact
        width: root.width
        implicitHeight: col.implicitHeight + 22
        hoverSelects: true
        pressable: false

        Column {
            id: col
            y: 11
            width: parent.width
            spacing: 6

            Item {
                width: parent.width
                height: 34

                AppGlyph {
                    id: icon
                    anchors.verticalCenter: parent.verticalCenter
                    node: root.stream
                    size: 26
                    live: root.peak > 0.02 && !root.muted
                }
                Column {
                    x: icon.width + 12
                    width: parent.width - x - mute.width - pct.width - 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Txt {
                        width: parent.width
                        text: Mixer.appName(root.stream)
                        font.pixelSize: 14
                        weight: Font.DemiBold
                        color: plate.lit ? Theme.select : Theme.text1
                    }
                    Txt {
                        visible: text !== ""
                        width: parent.width
                        text: Mixer.mediaName(root.stream)
                        font.pixelSize: 11
                        color: Theme.text3
                    }
                }
                Txt {
                    id: pct
                    anchors.right: mute.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    horizontalAlignment: Text.AlignRight
                    text: Math.round(root.volume * 100)
                    font.pixelSize: 14
                    weight: Font.Medium
                    color: root.muted ? Theme.text3 : Theme.text1
                }
                GlyphBtn {
                    id: mute
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: root.muted ? "volumeMute" : "volume"
                    iconSize: 16
                    alert: root.muted
                    label: I18n.t("mute")
                    onClicked: Mixer.toggleMute(root.stream)
                }
            }

            Slider {
                width: parent.width
                from: 0
                to: 100
                wheelStep: 5
                unit: "%"
                label: Mixer.appName(root.stream)
                value: Math.round(Math.min(1, root.volume) * 100)
                level: root.peak
                muted: root.muted
                onMoved: v => Mixer.setVolume(root.stream, v / 100)
            }

            // Where it plays; a press opens the devices.
            Item {
                width: parent.width
                height: 24

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.t("playsOn")
                        font.pixelSize: 12
                        color: Theme.gold
                    }
                    Pill {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitHeight: 22
                        icon: root.route ? Mixer.kindIcon(root.route) : "speaker"
                        value: root.route ? Mixer.shortName(root.route) : I18n.t("followDefault")
                        active: root.expanded
                        pad: 9
                        label: I18n.t("playsOn") + " " + value
                        onClicked: root.expanded = !root.expanded

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "chevronDown"
                            size: 12
                            color: Theme.text2
                            rotation: root.expanded ? 180 : 0

                            Behavior on rotation {
                                RotationAnimator {
                                    duration: Theme.t300
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }
                    }
                }
            }

            DevicePicker {
                width: parent.width
                shown: root.expanded
                devices: Mixer.sinks
                current: root.route
                defaultChoice: true
                onPicked: device => {
                    Mixer.move(root.stream, device);
                    root.expanded = false;
                }
            }
        }
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// Now playing with the large waveform, and the 10-band equalizer.
Column {
    id: root

    spacing: Theme.s4

    Component.onCompleted: Cava.watch(true)
    Component.onDestruction: Cava.watch(false)

    PanelHeader {
        width: parent.width
        title: I18n.t("nowPlaying")
        note: Media.source
    }

    Row {
        width: parent.width
        spacing: Theme.s4

        Cover {
            width: 96
            height: 96
            corner: Theme.rBtn
        }

        Column {
            width: parent.width - 96 - Theme.s4
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            Txt {
                width: parent.width
                text: Media.title || I18n.t("nothingPlaying")
                weight: Font.Medium
                font.pixelSize: Theme.fsTitle
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            Txt {
                width: parent.width
                text: Media.artist
                color: Theme.text2
            }
        }
    }

    Column {
        width: parent.width
        spacing: Theme.s2

        Waveform {
            width: parent.width
            height: 56
            levels: Cava.levels
            stars: 15
            color: Theme.text1
            progress: Media.progress

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => Media.seek(mouse.x / width)
            }
        }
        Item {
            width: parent.width
            height: 16

            Txt {
                anchors.left: parent.left
                text: Media.time(Media.position)
                mono: true
                color: Theme.text3
            }
            Txt {
                anchors.right: parent.right
                text: Media.time(Media.length)
                mono: true
                color: Theme.text3
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Theme.s2

        IconBtn {
            implicitWidth: 40
            implicitHeight: 40
            icon: "prev"
            label: I18n.t("previous")
            onClicked: Media.previous()
        }
        IconBtn {
            implicitWidth: 40
            implicitHeight: 40
            icon: Media.playing ? "pause" : "play"
            iconColor: Theme.text1
            label: Media.playing ? I18n.t("pause") : I18n.t("play")
            onClicked: Media.toggle()
        }
        IconBtn {
            implicitWidth: 40
            implicitHeight: 40
            icon: "next"
            label: I18n.t("next")
            onClicked: Media.next()
        }
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.hairline
    }

    // ── Equalizer
    Item {
        width: parent.width
        height: 32

        Txt {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("equalizer")
            weight: Font.Medium
        }
        Seg {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            label: I18n.t("equalizer")
            options: [
                {
                    label: I18n.t("on"),
                    value: true
                },
                {
                    label: I18n.t("off"),
                    value: false
                }
            ]
            current: Settings.o.eqEnabled
            onPicked: v => Eq.setEnabled(v)
        }
    }

    Txt {
        visible: Eq.failed
        width: parent.width
        wrapMode: Text.Wrap
        text: I18n.t("eqFailed")
        color: Theme.text3
        font.pixelSize: Theme.fsMeta
    }

    Row {
        id: bands
        width: parent.width
        opacity: Settings.o.eqEnabled ? 1 : 0.55

        Repeater {
            model: 10

            delegate: Column {
                id: band
                required property int index
                width: bands.width / 10
                spacing: Theme.s2

                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: {
                        const g = Settings.o.eqGains[band.index] ?? 0;
                        return (g > 0 ? "+" : "") + g;
                    }
                    mono: true
                    color: Theme.text3
                }
                VSlider {
                    anchors.horizontalCenter: parent.horizontalCenter
                    height: 120
                    label: I18n.t("band") + " " + band.index
                    value: Settings.o.eqGains[band.index] ?? 0
                    onMoved: v => Eq.setGain(band.index, v)
                }
                Txt {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: {
                        const f = Settings.eqFrequencies[band.index];
                        return f >= 1000 ? (f / 1000) + "k" : String(f);
                    }
                    mono: true
                    color: Theme.text2
                }
            }
        }
    }

    Grid {
        width: parent.width
        columns: 4
        spacing: Theme.s2

        Repeater {
            model: ["flat", "bass", "treble", "vocal", "pop", "rock", "jazz", "classic"]

            delegate: Btn {
                required property string modelData
                width: (root.width - 3 * Theme.s2) / 4
                text: I18n.t("eq_" + modelData)
                selected: Settings.o.eqPreset === modelData
                onClicked: Eq.applyPreset(modelData)
            }
        }
    }
}

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Bluetooth
import "../common"
import "../services"

// Control center: who and how long, now playing (the moment), quick
// toggles, volume, notifications and a quiet line of system figures.
Column {
    id: root

    property bool powerOpen: false
    property string armed: ""

    spacing: Theme.s4

    // ── Header
    Item {
        width: parent.width
        height: 40

        Column {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Txt {
                text: Sys.user + "@" + Sys.hostname
                weight: Font.Medium
            }
            Txt {
                text: I18n.t("upFor") + " " + Sys.formatUptime(Sys.uptime)
                mono: true
                color: Theme.text3
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.s1

            IconBtn {
                icon: "gear"
                label: I18n.t("settings")
                onClicked: ShellState.openSettings()
            }
            IconBtn {
                icon: "lock"
                label: I18n.t("lock")
                onClicked: {
                    ShellState.close();
                    Quickshell.execDetached(["sh", "-c", "command -v hyprlock >/dev/null && exec hyprlock || exec loginctl lock-session"]);
                }
            }
            IconBtn {
                icon: "power"
                label: I18n.t("power")
                active: root.powerOpen
                onClicked: {
                    root.powerOpen = !root.powerOpen;
                    root.armed = "";
                }
            }
        }
    }

    // ── Power: two steps, like the game's confirm. First click arms, second runs.
    Row {
        visible: root.powerOpen
        width: parent.width
        spacing: Theme.s2

        Repeater {
            model: [
                {
                    key: "shutdown",
                    icon: "power",
                    cmd: ["systemctl", "poweroff"]
                },
                {
                    key: "reboot",
                    icon: "reboot",
                    cmd: ["systemctl", "reboot"]
                },
                {
                    key: "logout",
                    icon: "logout",
                    cmd: ["sh", "-c", "loginctl terminate-session \"$XDG_SESSION_ID\""]
                }
            ]

            delegate: Btn {
                required property var modelData
                width: (root.width - 2 * Theme.s2) / 3
                icon: modelData.icon
                text: root.armed === modelData.key ? I18n.t("confirm") : I18n.t(modelData.key)
                primary: root.armed === modelData.key
                onClicked: {
                    if (root.armed === modelData.key)
                        Quickshell.execDetached(modelData.cmd);
                    else
                        root.armed = modelData.key;
                }
            }
        }
    }

    // ── Now playing: the one rich element in the panel
    Rectangle {
        visible: Media.present
        width: parent.width
        height: mediaCol.implicitHeight + 2 * Theme.s4
        radius: Theme.rRow
        color: Theme.well
        border.width: 1
        border.color: Theme.hairline

        Column {
            id: mediaCol
            anchors.fill: parent
            anchors.margins: Theme.s4
            spacing: Theme.s3

            Item {
                width: parent.width
                height: 48

                Cover {
                    id: cover
                    anchors.left: parent.left
                    width: 48
                    height: 48
                }

                MouseArea {
                    anchors.left: cover.right
                    anchors.right: controls.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: Theme.s3
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ShellState.toggle("media", ShellState.panelScreen, -1)

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        spacing: 2

                        Txt {
                            width: parent.width
                            text: Media.title || I18n.t("nothingPlaying")
                            weight: Font.Medium
                        }
                        Txt {
                            width: parent.width
                            text: Media.artist
                            color: Theme.text2
                        }
                    }
                }

                Row {
                    id: controls
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    IconBtn {
                        icon: "prev"
                        iconSize: 16
                        label: I18n.t("previous")
                        onClicked: Media.previous()
                    }
                    IconBtn {
                        icon: Media.playing ? "pause" : "play"
                        iconSize: 16
                        iconColor: Theme.text1
                        label: Media.playing ? I18n.t("pause") : I18n.t("play")
                        onClicked: Media.toggle()
                    }
                    IconBtn {
                        icon: "next"
                        iconSize: 16
                        label: I18n.t("next")
                        onClicked: Media.next()
                    }
                }
            }

            // The waveform doubles as the progress line: played part lit.
            Waveform {
                width: parent.width
                height: 44
                levels: Cava.levels
                stars: 13
                color: Theme.text1
                progress: Media.progress
                Component.onCompleted: Cava.watch(true)
                Component.onDestruction: Cava.watch(false)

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
    }

    // ── Quick toggles
    Grid {
        width: parent.width
        columns: 3
        spacing: Theme.s2

        Toggle {
            icon: Net.wifiEnabled ? "wifi" : "wifiOff"
            text: I18n.t("wifi")
            on: Net.wifiEnabled
            onClicked: Net.setWifi(!Net.wifiEnabled)
        }
        Toggle {
            readonly property var adapter: Bluetooth.defaultAdapter
            icon: "bluetooth"
            text: I18n.t("bluetooth")
            on: adapter?.enabled ?? false
            usable: adapter !== null
            onClicked: if (adapter)
                adapter.enabled = !adapter.enabled
        }
        Toggle {
            icon: Settings.o.dnd ? "bellOff" : "bell"
            text: I18n.t("dnd")
            on: Settings.o.dnd
            onClicked: Settings.o.dnd = !Settings.o.dnd
        }
        Toggle {
            icon: "sunset"
            text: I18n.t("nightLight")
            on: NightLight.on
            usable: NightLight.available
            onClicked: NightLight.on = !NightLight.on
        }
        Toggle {
            property bool game: false
            icon: "gamepad"
            text: I18n.t("gameMode")
            on: game
            onClicked: {
                game = !game;
                Hypr.setGameMode(game);
            }
        }
        Toggle {
            icon: Audio.micMuted ? "micOff" : "mic"
            text: I18n.t("microphone")
            on: !Audio.micMuted
            onClicked: Audio.toggleMic()
        }
    }

    // ── Volume and brightness
    Column {
        width: parent.width
        spacing: Theme.s3

        Row {
            width: parent.width
            spacing: Theme.s3

            IconBtn {
                anchors.verticalCenter: parent.verticalCenter
                icon: Audio.muted ? "volumeMute" : "volume"
                label: I18n.t("mute")
                onClicked: Audio.toggleMute()
            }
            Slider {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 32 - 40 - 2 * Theme.s3
                label: I18n.t("volume")
                from: 0
                to: 100
                value: Math.round(Audio.volume * 100)
                onMoved: v => Audio.setVolume(v / 100)
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(Audio.volume * 100)
                mono: true
                color: Theme.text2
            }
        }

        Row {
            visible: Brightness.available
            width: parent.width
            spacing: Theme.s3

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                name: "sun"
                color: Theme.text3
            }
            Slider {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 32 - 40 - 2 * Theme.s3
                label: I18n.t("brightness")
                from: 1
                to: 100
                value: Math.round(Brightness.value * 100)
                onMoved: v => Brightness.set(v / 100)
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(Brightness.value * 100)
                mono: true
                color: Theme.text2
            }
        }
    }

    // ── Notifications
    Column {
        visible: Notifs.count > 0
        width: parent.width
        spacing: Theme.s2

        Item {
            width: parent.width
            height: 28

            Txt {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("notifications") + "  " + Notifs.count
                color: Theme.text2
                font.pixelSize: Theme.fsMeta
            }
            Btn {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                size: 28
                text: I18n.t("clearAll")
                onClicked: Notifs.clearAll()
            }
        }

        Repeater {
            model: Notifs.all.slice(-4).reverse()

            delegate: NotifItem {
                required property var modelData
                width: root.width
                notification: modelData
            }
        }
    }

    // ── Figures
    Rectangle {
        width: parent.width
        height: 1
        color: Theme.hairline
    }
    Row {
        width: parent.width
        spacing: Theme.s4

        Txt {
            text: I18n.t("cpu") + " " + Math.round(Sys.cpu * 100) + "%"
            mono: true
            color: Theme.text3
        }
        Txt {
            text: I18n.t("ram") + " " + Sys.formatBytes(Sys.memUsed, true) + " / " + Sys.formatBytes(Sys.memTotal, true)
            mono: true
            color: Theme.text3
        }
        Txt {
            visible: Thermals.cpu > 0
            text: Math.round(Thermals.cpu) + " °C"
            mono: true
            color: Theme.text3
        }
    }

    component Toggle: Rectangle {
        id: tile

        property string icon: ""
        property string text: ""
        property bool on: false
        property bool usable: true

        signal clicked

        width: (parent.width - 2 * Theme.s2) / 3
        height: 64
        radius: Theme.rRow
        opacity: tile.usable ? 1 : 0.45
        color: tile.on ? Theme.alpha(Theme.raised, 0.95) : (mouse.containsMouse ? Theme.hover : Theme.alpha(Theme.deepest, 0.35))
        border.width: tile.activeFocus ? 2 : 1
        border.color: tile.activeFocus ? Theme.accent : (tile.on ? Theme.hairlineStrong : Theme.hairline)
        scale: mouse.pressed ? 0.97 : 1
        activeFocusOnTab: tile.usable
        Accessible.role: Accessible.CheckBox
        Accessible.name: tile.text
        Accessible.checked: tile.on
        Keys.onReturnPressed: tile.clicked()
        Keys.onSpacePressed: tile.clicked()

        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.fast
            }
        }

        Rectangle {
            visible: tile.on
            x: tile.radius
            y: 1
            width: parent.width - 2 * tile.radius
            height: 1
            color: Theme.highlight
        }

        Icon {
            x: Theme.s3
            y: Theme.s3
            name: tile.icon
            color: tile.on ? Theme.accent : Theme.text3
        }
        Txt {
            x: Theme.s3
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.s3 - 2
            width: parent.width - 2 * Theme.s3
            text: tile.text
            font.pixelSize: Theme.fsMeta
            color: tile.on ? Theme.text1 : Theme.text2
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: tile.usable
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.clicked()
        }
    }
}

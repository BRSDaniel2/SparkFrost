import QtQuick
import "../common"
import "../services"

// Now playing, volume, network, notifications and the control center, as
// bare line icons. Unread notifications show a red diamond on the bell.
Row {
    id: root

    property var screen: null

    spacing: 4

    function isOpen(panel) {
        return ShellState.openPanel === panel && ShellState.panelScreen === root.screen;
    }

    BarItem {
        visible: Media.present && Media.title !== ""
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("media")
        label: I18n.t("nowPlaying") + ": " + Media.title
        onClicked: x => ShellState.toggle("media", root.screen, x)

        Marker {
            anchors.verticalCenter: parent.verticalCenter
            color: Media.playing ? Theme.khaki : Theme.text3
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 170)
            elide: Text.ElideRight
            text: Media.title
            font.pixelSize: 13
            color: Theme.text1
        }
    }

    BarItem {
        anchors.verticalCenter: parent.verticalCenter
        label: I18n.t("volume") + " " + Math.round(Audio.volume * 100) + "%"
        onClicked: x => ShellState.toggle("cc", root.screen, x)
        onRightClicked: x => {
            if (ShellState.openPanel === "media" && ShellState.soundTab === "mix" && ShellState.panelScreen === root.screen)
                ShellState.close();
            else
                ShellState.openSound("mix", root.screen, x);
        }
        onMiddleClicked: Audio.toggleMute()
        onScrolled: d => Audio.setVolume(Audio.volume + d * 0.05)

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Audio.muted ? "volumeMute" : "volume"
            size: 16
            color: Audio.muted ? Theme.badge : Theme.text2
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Audio.volume * 100)
            weight: Font.Medium
            font.pixelSize: 13
            color: Theme.text1
        }
    }

    // The programs running in the background (the tray), in a small panel.
    // A gold diamond while one of them asks for attention.
    BarItem {
        visible: Settings.o.trayButton && Tray.count > 0
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("tray")
        label: I18n.t("tray") + " · " + Tray.count
        onClicked: x => ShellState.toggle("tray", root.screen, x)

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18

            Icon {
                anchors.centerIn: parent
                name: "tray"
                size: 16
                color: root.isOpen("tray") ? Theme.select : Theme.text2
            }
            Rectangle {
                visible: Tray.attention
                x: 13
                y: -1
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.gold
            }
        }
    }

    BarItem {
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("network")
        label: I18n.t("network")
        onClicked: x => ShellState.toggle("network", root.screen, x)

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: !Net.connected ? "netOff" : (Net.type === "wifi" ? "wifi" : "ethernet")
            size: 16
            color: Net.connected ? Theme.text2 : Theme.text3
        }
    }

    BarItem {
        anchors.verticalCenter: parent.verticalCenter
        label: I18n.t("notifications")
        onClicked: x => ShellState.toggle("cc", root.screen, x)

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 18
            height: 18

            Icon {
                anchors.centerIn: parent
                name: Notifs.dnd ? "bellOff" : "bell"
                size: 16
                color: Theme.text2
            }
            Badge {
                visible: Notifs.count > 0
                x: 9
                y: -7
                size: 14
                label: Notifs.count > 9 ? "9+" : String(Notifs.count)
            }
        }
    }

    BarItem {
        anchors.verticalCenter: parent.verticalCenter
        active: root.isOpen("cc")
        label: I18n.t("controlCenter")
        onClicked: x => ShellState.toggle("cc", root.screen, x)

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "sliders"
            size: 16
            color: root.isOpen("cc") ? Theme.select : Theme.text2
        }
    }
}

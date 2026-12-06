import QtQuick
import "../common"
import "../services"

// Now playing, volume, network, notifications and the control center.
Island {
    id: root

    property var screen: null

    padLeft: Theme.s1
    padRight: Theme.s1

    Chip {
        visible: Media.present && Media.title !== ""
        anchors.verticalCenter: parent.verticalCenter
        mono: false
        label: I18n.t("nowPlaying") + ": " + Media.title
        active: ShellState.openPanel === "media" && ShellState.panelScreen === root.screen
        onClicked: x => ShellState.toggle("media", root.screen, x)

        Star {
            anchors.verticalCenter: parent.verticalCenter
            size: 8
            color: Media.playing ? Theme.accent : Theme.text3
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 140)
            text: Media.title
            color: Theme.text2
        }
    }

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        icon: Audio.muted ? "volumeMute" : "volume"
        text: Math.round(Audio.volume * 100) + "%"
        minTextWidth: 30
        label: I18n.t("volume") + " " + text
        onClicked: x => ShellState.toggle("cc", root.screen, x)
        onScrolled: d => Audio.setVolume(Audio.volume + d * 0.05)
    }

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        icon: !Net.connected ? "netOff" : (Net.type === "wifi" ? "wifi" : "ethernet")
        iconColor: Net.connected ? Theme.text2 : Theme.text3
        label: I18n.t("network")
        active: ShellState.openPanel === "network" && ShellState.panelScreen === root.screen
        onClicked: x => ShellState.toggle("network", root.screen, x)
    }

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        icon: Settings.o.dnd ? "bellOff" : "bell"
        iconColor: Theme.text2
        text: Notifs.count > 0 ? String(Notifs.count) : ""
        label: I18n.t("notifications")
        onClicked: x => ShellState.toggle("cc", root.screen, x)
    }

    Chip {
        anchors.verticalCenter: parent.verticalCenter
        icon: "sliders"
        iconColor: ShellState.openPanel === "cc" && ShellState.panelScreen === root.screen ? Theme.accent : Theme.text2
        active: ShellState.openPanel === "cc" && ShellState.panelScreen === root.screen
        label: I18n.t("controlCenter")
        onClicked: x => ShellState.toggle("cc", root.screen, x)
    }
}

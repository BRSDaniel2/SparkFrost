import QtQuick
import Quickshell
import "../common"
import "../services"

// Time, date and the weather at a glance. Opens the calendar.
Chip {
    id: root

    property var screen: null

    mono: false
    label: I18n.t("calendar")
    onClicked: x => ShellState.toggle("calendar", root.screen, x)

    SystemClock {
        id: clock
        precision: Settings.o.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    Txt {
        anchors.verticalCenter: parent.verticalCenter
        text: I18n.time(clock.date, Settings.o.showSeconds)
        weight: Font.Medium
        font.pixelSize: Theme.fsTitle
    }
    Txt {
        anchors.verticalCenter: parent.verticalCenter
        text: I18n.shortDate(clock.date)
        color: Theme.text2
    }
    Row {
        visible: Weather.ready
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.s1

        Item {
            width: Theme.s1
            height: 1
        }
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Weather.icon
            size: 16
            color: Theme.text3
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(Weather.temp) + "°"
            mono: true
            color: Theme.text2
        }
    }
}

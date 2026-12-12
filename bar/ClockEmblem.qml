import QtQuick
import QtQuick.Shapes
import Quickshell
import "../common"
import "../services"

// Time, date and the weather. Opens the calendar.
//   "emblem": the time between two crescents on the bar's line, the date in
//             gold under it, small diamonds where the line meets it;
//   "row":    time, date in gold and the weather in a pill;
//   "stack":  time over date, for the crystal prism.
Item {
    id: root

    property var screen: null
    property string look: "emblem"
    property real lineY: root.height / 2

    readonly property bool open: ShellState.openPanel === "calendar" && ShellState.panelScreen === root.screen
    readonly property string timeText: I18n.time(clock.date, Settings.o.showSeconds)
    readonly property string dateText: I18n.shortDate(clock.date)
    readonly property string weatherText: Weather.ready ? Math.round(Weather.temp) + "°" : ""

    implicitWidth: root.look === "emblem" ? 216 : (root.look === "row" ? rowContent.implicitWidth + 12 : Math.max(stackTime.implicitWidth, stackDate.implicitWidth) + 24)
    implicitHeight: root.look === "row" ? 30 : 46

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: I18n.t("calendar") + " " + root.timeText
    Keys.onReturnPressed: root.toggle()

    function toggle() {
        ShellState.toggle("calendar", root.screen, root.mapToItem(null, root.width / 2, 0).x);
    }

    SystemClock {
        id: clock
        precision: Settings.o.showSeconds && !ShellState.quiet ? SystemClock.Seconds : SystemClock.Minutes
    }

    // ── Emblem
    Item {
        visible: root.look === "emblem"
        anchors.fill: parent

        readonly property real cx: width / 2

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Theme.alpha(Theme.accent, root.open || mouse.containsMouse ? 0.95 : 0.7)
                strokeWidth: 1.3
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg {
                    readonly property real c: root.width / 2
                    readonly property real t: root.lineY - 18
                    readonly property real b: root.lineY + 24
                    path: `M ${c - 48} ${t} Q ${c - 74} ${root.lineY + 3} ${c - 48} ${b} M ${c + 48} ${t} Q ${c + 74} ${root.lineY + 3} ${c + 48} ${b}`
                }
            }
            ShapePath {
                strokeColor: Theme.alpha(Theme.accent, 0.28)
                strokeWidth: 1
                fillColor: "transparent"
                PathSvg {
                    readonly property real c: root.width / 2
                    readonly property real t: root.lineY - 22
                    readonly property real b: root.lineY + 28
                    path: `M ${c - 58} ${t} Q ${c - 90} ${root.lineY + 3} ${c - 58} ${b} M ${c + 58} ${t} Q ${c + 90} ${root.lineY + 3} ${c + 58} ${b}`
                }
            }
        }
        Rectangle {
            x: 2
            y: root.lineY - 3
            width: 6
            height: 6
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.text1, 0.6)
        }
        Rectangle {
            x: root.width - 8
            y: root.lineY - 3
            width: 6
            height: 6
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.text1, 0.6)
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.lineY - height / 2
            text: root.timeText
            font.pixelSize: 21
            weight: Font.DemiBold
            color: root.open ? Theme.select : Theme.text1
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.lineY + 13
            text: root.weatherText !== "" ? root.dateText + "  ·  " + root.weatherText : root.dateText
            font.pixelSize: 11
            weight: Font.Medium
            font.letterSpacing: 0.6
            color: Theme.gold
        }
    }

    // ── Row
    Row {
        id: rowContent
        visible: root.look === "row"
        anchors.centerIn: parent
        spacing: 12

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.timeText
            font.pixelSize: 20
            weight: Font.DemiBold
            color: root.open ? Theme.select : Theme.text1
        }
        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.dateText
            font.pixelSize: 12
            weight: Font.Medium
            color: Theme.gold
        }
        Pill {
            visible: Weather.ready
            anchors.verticalCenter: parent.verticalCenter
            icon: Weather.icon
            value: root.weatherText
            onClicked: root.toggle()
        }
    }

    // ── Stack
    Column {
        visible: root.look === "stack"
        anchors.centerIn: parent
        spacing: 0

        Txt {
            id: stackTime
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.timeText
            font.pixelSize: 19
            weight: Font.DemiBold
            color: root.open ? Theme.select : Theme.text1
        }
        Txt {
            id: stackDate
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.weatherText !== "" ? root.dateText + "  ·  " + root.weatherText : root.dateText
            font.pixelSize: 10
            weight: Font.Medium
            font.letterSpacing: 0.5
            color: Theme.gold
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggle()
        z: -1
    }
}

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

    implicitWidth: root.look === "emblem" ? emblem.textW + 84 : (root.look === "row" ? rowContent.implicitWidth + 12 : Math.max(stackTime.implicitWidth, stackDate.implicitWidth) + 24)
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
    // The time over the date, centred on the bar's line between two pairs of
    // crescents. The crescents are sized from the text, so the date never
    // reaches past them, and the line meets the emblem at their widest point.
    Item {
        id: emblem

        readonly property real c: width / 2
        readonly property real cy: root.lineY
        // The wider of the two lines, in 8 px steps so the emblem keeps its
        // width as the minutes and degrees change.
        readonly property real textW: Math.ceil(Math.max(emblemTime.implicitWidth, emblemDate.implicitWidth) / 8) * 8
        // Measured on the glyphs that show, not on the line boxes: the time's
        // figures, a gap, the date's capitals and room for its comma.
        readonly property real capT: timeMetrics.capitalHeight || timeMetrics.ascent * 0.7
        readonly property real capD: dateMetrics.capitalHeight || dateMetrics.ascent * 0.7
        readonly property real gap: 5
        readonly property real blockH: capT + gap + capD + 2
        readonly property real blockTop: cy - blockH / 2
        // Inner crescents: tips just past the text, 9 px of bulge; the outer
        // pair echoes them 10 px further out and stays inside the bar.
        readonly property real a: textW / 2 + 5
        readonly property real h: Math.min(cy - 3, blockH / 2 + 6)

        // A mirrored pair: tips at ±a, bulging b further out at the centre.
        function pair(a, b, h) {
            const c = emblem.c, y = emblem.cy;
            return `M ${c - a} ${y - h} Q ${c - a - 2 * b} ${y} ${c - a} ${y + h} M ${c + a} ${y - h} Q ${c + a + 2 * b} ${y} ${c + a} ${y + h}`;
        }

        visible: root.look === "emblem"
        anchors.fill: parent

        FontMetrics {
            id: timeMetrics
            font: emblemTime.font
        }
        FontMetrics {
            id: dateMetrics
            font: emblemDate.font
        }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Theme.alpha(Theme.accent, root.open || mouse.containsMouse ? 0.95 : 0.7)
                strokeWidth: 1.3
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg {
                    path: emblem.pair(emblem.a, 9, emblem.h)
                }
            }
            ShapePath {
                strokeColor: Theme.alpha(Theme.accent, 0.28)
                strokeWidth: 1
                fillColor: "transparent"
                PathSvg {
                    path: emblem.pair(emblem.a + 10, 13, emblem.h + 3)
                }
            }
        }
        // Where the bar's line meets the emblem.
        Rectangle {
            x: 2
            y: emblem.cy - 3
            width: 6
            height: 6
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.text1, 0.6)
        }
        Rectangle {
            x: root.width - 8
            y: emblem.cy - 3
            width: 6
            height: 6
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.text1, 0.6)
        }
        Txt {
            id: emblemTime
            anchors.horizontalCenter: parent.horizontalCenter
            y: emblem.blockTop + emblem.capT - baselineOffset
            text: root.timeText
            font.pixelSize: 21
            weight: Font.DemiBold
            color: root.open ? Theme.select : Theme.text1
        }
        Txt {
            id: emblemDate
            anchors.horizontalCenter: parent.horizontalCenter
            y: emblem.blockTop + emblem.capT + emblem.gap + emblem.capD - baselineOffset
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
            id: rowTime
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

    // ── The minute turning (Settings → Bar → Clock): a brief light behind
    // the time and, on the emblem, a glint at each crescent. Render-thread
    // animators, under a second, once a minute; nothing while at rest.
    property int lastMinute: -1
    Component.onCompleted: root.lastMinute = clock.date.getMinutes()
    onTimeTextChanged: {
        const m = clock.date.getMinutes();
        if (root.lastMinute >= 0 && m !== root.lastMinute && Settings.o.clockFlourish && Theme.live && root.visible)
            flourish.restart();
        root.lastMinute = m;
    }
    // Where the time sits, for the light behind it.
    readonly property point timeAt: {
        if (root.look === "row")
            return Qt.point(rowContent.x + rowTime.x + rowTime.width / 2, root.height / 2);
        if (root.look === "stack")
            return Qt.point(root.width / 2, (root.height - stackTime.height - stackDate.height) / 2 + stackTime.height / 2);
        return Qt.point(root.width / 2, emblem.blockTop + emblem.capT / 2);
    }

    Glow {
        id: minuteGlow
        z: -1
        width: 104
        height: 38
        x: root.timeAt.x - width / 2
        y: root.timeAt.y - height / 2
        color: Theme.accent
        strength: 0.75
        core: 0.12
        opacity: 0
    }
    Repeater {
        model: root.look === "emblem" ? [-1, 1] : []
        Star {
            id: glint
            required property int modelData
            x: emblem.c + glint.modelData * (emblem.a + 9) - width / 2
            y: emblem.cy - height / 2
            size: 9
            stretchY: 1.4
            color: "white"
            glow: 0.35
            opacity: 0
            scale: 0.3

            Connections {
                target: flourish
                function onStarted() {
                    glintAnim.restart();
                }
            }
            SequentialAnimation {
                id: glintAnim
                PauseAnimation {
                    duration: Math.round(120 * Theme.k)
                }
                ParallelAnimation {
                    OpacityAnimator {
                        target: glint
                        from: 0
                        to: 1
                        duration: Math.max(1, Math.round(160 * Theme.k))
                        easing.type: Easing.OutCubic
                    }
                    ScaleAnimator {
                        target: glint
                        from: 0.3
                        to: 1.1
                        duration: Math.max(1, Math.round(380 * Theme.k))
                        easing.type: Easing.OutCubic
                    }
                }
                OpacityAnimator {
                    target: glint
                    from: 1
                    to: 0
                    duration: Math.max(1, Math.round(420 * Theme.k))
                    easing.type: Easing.InCubic
                }
            }
        }
    }
    SequentialAnimation {
        id: flourish
        OpacityAnimator {
            target: minuteGlow
            from: 0
            to: 1
            duration: Math.max(1, Math.round(220 * Theme.k))
            easing.type: Easing.OutCubic
        }
        OpacityAnimator {
            target: minuteGlow
            from: 1
            to: 0
            duration: Math.max(1, Math.round(700 * Theme.k))
            easing.type: Easing.InOutSine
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

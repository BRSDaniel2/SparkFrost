pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import "../common"

// What the lock screen shows: a night sky, a large clock, you, and a line
// where each key you type sets an ice star. It only draws and asks; whether
// the password is right is told to it from outside (`state`).
FocusScope {
    id: root

    // "idle" | "busy" | "failed" | "ok"
    property string phase: "idle"
    property string message: ""
    property string user: ""
    // The keyboard is on the prompt.
    readonly property bool ready: field.activeFocus
    signal entered(string password)

    readonly property real k: Math.max(0.6, Math.min(root.width / 1920, root.height / 1080)) * Theme.zoom
    readonly property bool open: root.phase === "ok"
    property var now: new Date()
    property point look: Qt.point(0, 0)
    readonly property string avatar: {
        const p = String(Settings.o.avatar ?? "").replace(/^~/, Quickshell.env("HOME") ?? "");
        return p === "" ? "" : "file://" + p.split("/").map(encodeURIComponent).join("/");
    }

    focus: true

    onPhaseChanged: {
        if (root.phase === "failed") {
            field.clear();
            shake.restart();
            crack.restart();
        } else if (root.phase === "ok")
            leave.restart();
    }
    // The clock steps with the second, and rests while nobody can see it.
    function tick() {
        root.now = new Date();
        step.interval = 1005 - root.now.getMilliseconds();
    }
    onVisibleChanged: if (root.visible)
        root.tick()
    Component.onCompleted: root.tick()
    Timer {
        id: step
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: root.tick()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.deepest
    }
    // One half of the sky and its mirror image, so both sides are the same;
    // the Ryoku edition has its sun in the middle of a whole one.
    Repeater {
        model: Theme.ryoku ? 1 : 2
        delegate: Item {
            id: half
            required property int index
            x: half.index === 0 && !Theme.ryoku ? root.width / 2 : 0
            width: Theme.ryoku ? root.width : root.width / 2
            height: root.height
            clip: true
            transform: Scale {
                origin.x: half.width / 2
                xScale: half.index === 1 ? -1 : 1
            }
            // Past the seam, so the plate's own edge stays out of sight.
            Scene {
                id: sky
                x: Theme.ryoku ? 0 : -6
                width: half.width - x
                height: half.height
                cut: 0
                seed: 0.62
                centred: Theme.ryoku
                aim: Qt.point(half.index === 0 ? root.look.x : -root.look.x, root.look.y)
                Component.onCompleted: sky.open()
            }
        }
    }
    // Quiet behind the words.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.15
                color: "transparent"
            }
            GradientStop {
                position: 0.55
                color: Theme.alpha(Theme.deepest, Theme.ryoku ? 0.2 : 0.55)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.deepest, Theme.ryoku ? 0 : 0.15)
            }
        }
    }
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: typing.running ? Qt.BlankCursor : Qt.ArrowCursor
        onPositionChanged: mouse => root.look = Qt.point(mouse.x / Math.max(1, width) * 2 - 1, mouse.y / Math.max(1, height) * 2 - 1)
        onPressed: field.forceActiveFocus()
    }
    Timer {
        id: typing
        interval: 4000
    }

    Item {
        id: middle
        property real push: 0
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: middle.push
        width: 720
        height: 560
        scale: root.k * (1 + 0.05 * leave.gone)
        opacity: come.p * (1 - leave.gone)

        // ── The time
        Txt {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            text: I18n.time(root.now, false)
            font.pixelSize: 148
            font.letterSpacing: 6
            weight: Font.Light
            color: Theme.select
        }
        Row {
            id: day
            anchors.horizontalCenter: parent.horizontalCenter
            y: 176
            spacing: 16

            Rectangle {
                y: day.height / 2
                width: 110 * come.p
                height: 1
                color: Theme.alpha(Theme.khaki, 0.7)
            }
            Txt {
                text: I18n.cap(I18n.longDate(root.now))
                font.pixelSize: 19
                font.letterSpacing: 1
                color: Theme.gold
            }
            Rectangle {
                y: day.height / 2
                width: 110 * come.p
                height: 1
                color: Theme.alpha(Theme.khaki, 0.7)
            }
        }

        // ── You
        Item {
            id: face
            anchors.horizontalCenter: parent.horizontalCenter
            y: 262
            width: 104
            height: 104

            FramedArt {
                id: portrait
                anchors.fill: parent
                anchors.margins: 9
                visible: false
                layer.enabled: true
                source: root.avatar
                frame: Settings.o.avatarFrame ?? ({})
            }
            Rectangle {
                id: disc
                anchors.fill: portrait
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: portrait
                visible: root.avatar !== "" && !Privacy.on
                source: portrait
                maskEnabled: true
                maskSource: disc
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1
            }
            Icon {
                anchors.centerIn: parent
                visible: root.avatar === "" || Privacy.on
                name: "lock"
                size: 34
                color: Theme.select
            }
            Sigil {
                anchors.centerIn: parent
                radius: 50
                bare: true
                lit: true
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 380
            visible: !Privacy.on
            text: Settings.o.profileName !== "" ? Settings.o.profileName : root.user
            font.pixelSize: 20
            weight: Font.DemiBold
        }

        // ── The password
        Item {
            id: line
            anchors.horizontalCenter: parent.horizontalCenter
            y: 428
            width: 380
            height: 54

            Rectangle {
                anchors.fill: parent
                color: Theme.alpha(Theme.deepest, 0.72)
                border.width: 1
                border.color: root.phase === "failed" ? Theme.alpha(Theme.critical, 0.8) : Theme.alpha(Theme.khaki, field.activeFocus ? 0.55 : 0.3)
                Behavior on border.color {
                    ColorAnimation {
                        duration: Theme.t300
                    }
                }
            }
            // Corners.
            Repeater {
                model: 4
                delegate: Item {
                    id: corner
                    required property int index
                    x: corner.index % 2 === 0 ? -4 : line.width + 4
                    y: corner.index < 2 ? -4 : line.height + 4
                    Rectangle {
                        x: corner.index % 2 === 0 ? 0 : -12
                        y: corner.index < 2 ? 0 : -1
                        width: 12
                        height: 1
                        color: Theme.select
                    }
                    Rectangle {
                        x: corner.index % 2 === 0 ? 0 : -1
                        y: corner.index < 2 ? 0 : -12
                        width: 1
                        height: 12
                        color: Theme.select
                    }
                }
            }
            TextInput {
                id: field
                anchors.fill: parent
                focus: true
                // Drawn as stars below; the text itself is never shown.
                opacity: 0
                echoMode: TextInput.Password
                passwordMaskDelay: 0
                inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                activeFocusOnTab: true
                maximumLength: 512
                readOnly: root.phase === "busy" || root.open
                Accessible.role: Accessible.EditableText
                Accessible.name: I18n.t("lockAsk")
                Accessible.passwordEdit: true
                onTextEdited: typing.restart()
                onAccepted: {
                    if (field.text !== "" && !field.readOnly)
                        root.entered(field.text);
                }
                Keys.onEscapePressed: field.clear()
                Component.onCompleted: field.forceActiveFocus()
            }
            Txt {
                anchors.centerIn: parent
                visible: field.length === 0
                text: I18n.t("lockAsk")
                font.pixelSize: 14
                color: Theme.text3
            }
            Row {
                id: stars
                anchors.centerIn: parent
                spacing: 6
                Repeater {
                    // Past this many the row says no more, on purpose.
                    model: Math.min(14, field.length)
                    delegate: Item {
                        id: mark
                        required property int index
                        width: 17
                        height: 20
                        Star {
                            anchors.centerIn: parent
                            size: 19
                            color: mark.index % 3 === 1 ? Theme.gold : Theme.accent
                            glow: 0.55
                            scale: root.phase === "busy" ? 0.8 + 0.25 * Math.sin(pulse.t * 7 - mark.index * 0.7) : 1
                            NumberAnimation on rotation {
                                from: 90
                                to: 0
                                duration: Theme.t300
                                easing.type: Easing.OutCubic
                            }
                            NumberAnimation on opacity {
                                from: 0
                                to: 1
                                duration: Theme.t200
                            }
                        }
                    }
                }
            }
            // A crack across it when the password was wrong.
            Canvas {
                id: cracks
                anchors.fill: parent
                anchors.margins: -14
                opacity: 0
                onPaint: {
                    const c = getContext("2d"), w = width, h = height;
                    c.reset();
                    c.strokeStyle = String(Theme.critical);
                    c.lineWidth = 1.2;
                    let seed = 7 + root.now.getSeconds();
                    const r = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
                    for (let i = 0; i < 9; i++) {
                        let x = w * (0.42 + 0.16 * r()), y = h / 2, a = r() * 6.283;
                        c.beginPath();
                        c.moveTo(x, y);
                        for (let j = 0; j < 6; j++) {
                            a += (r() - 0.5) * 0.9;
                            x += Math.cos(a) * w * 0.05;
                            y += Math.sin(a) * h * 0.10;
                            c.lineTo(x, y);
                        }
                        c.stroke();
                    }
                }
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 496
            text: root.phase === "failed" && root.message !== "" ? root.message : root.phase === "busy" ? I18n.t("lockBusy") : ""
            font.pixelSize: 14
            color: root.phase === "failed" ? Theme.warning : Theme.text2
        }
        Pulse {
            id: pulse
            want: root.phase === "busy"
        }
    }

    // ── Coming, a wrong word, going
    NumberAnimation {
        id: come
        property real p: 0
        target: come
        property: "p"
        from: 0
        to: 1
        running: true
        duration: Math.max(1, Theme.t500)
        easing.type: Easing.OutCubic
    }
    SequentialAnimation {
        id: shake
        loops: 1
        NumberAnimation {
            target: middle
            property: "push"
            to: -14
            duration: Theme.t100
        }
        NumberAnimation {
            target: middle
            property: "push"
            to: 11
            duration: Theme.t100
        }
        NumberAnimation {
            target: middle
            property: "push"
            to: 0
            duration: Theme.t300
            easing.type: Easing.OutElastic
        }
    }
    SequentialAnimation {
        id: crack
        ScriptAction {
            script: cracks.requestPaint()
        }
        NumberAnimation {
            target: cracks
            property: "opacity"
            from: 0
            to: 0.9
            duration: Theme.t100
        }
        NumberAnimation {
            target: cracks
            property: "opacity"
            to: 0
            duration: 1400
            easing.type: Easing.InQuad
        }
    }
    NumberAnimation {
        id: leave
        property real gone: 0
        target: leave
        property: "gone"
        from: 0
        to: 1
        duration: Math.max(1, Theme.t200)
        easing.type: Easing.InCubic
    }
}

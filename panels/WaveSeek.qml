import QtQuick
import "../common"
import "../services"

// The waveform as the song's progress line. The played part is lit and
// brightens toward the playhead, a star that travels with the music and
// swells with the bass. Under the pointer the stars rise, a ghost line and
// the time there follow it; a click leaves a ripple and the playhead glides
// to the new place. Arrow keys jump five seconds.
Item {
    id: root

    property int stars: 13
    property real waveHeight: 30
    property bool showTimes: true
    // After a jump, ignore position reports until the player has caught up.
    property real holdUntil: 0

    implicitHeight: root.waveHeight + (root.showTimes ? 18 : 0)
    activeFocusOnTab: Media.canSeek
    Accessible.role: Accessible.Slider
    Accessible.name: I18n.t("position")
    Keys.onLeftPressed: root.jump(-5)
    Keys.onRightPressed: root.jump(5)

    Component.onCompleted: {
        Cava.watch(true);
        root.sync();
    }
    Component.onDestruction: Cava.watch(false)

    function rate() {
        return Media.playing && Media.length > 0 ? 1 / Media.length : 0;
    }
    function sync() {
        if (Date.now() < root.holdUntil)
            return;
        wave.report(Media.progress, root.rate());
    }
    function jump(seconds) {
        if (!Media.canSeek)
            return;
        const p = Math.max(0, Math.min(1, (Media.position + seconds) / Media.length));
        root.holdUntil = Date.now() + 1200;
        wave.glideTo(p, root.rate());
        Media.seekBy(seconds);
    }

    Connections {
        target: Media
        function onPositionChanged() {
            root.sync();
        }
        function onPlayingChanged() {
            root.holdUntil = 0;
            root.sync();
        }
        function onLengthChanged() {
            root.holdUntil = 0;
            root.sync();
        }
    }

    Waveform {
        id: wave
        width: root.width
        height: root.waveHeight
        levels: Cava.levels
        stars: root.stars
        color: Theme.text1
        headColor: Theme.select
        head: Media.progress >= 0 ? 1 : 0
        hover: mouse.containsMouse && Media.canSeek ? mouse.mouseX : -1
        animate: ShellState.panelOpen
    }

    Rectangle {
        x: Math.round(Math.max(0, Math.min(root.width - 1, mouse.mouseX)))
        y: 3
        width: 1
        height: root.waveHeight - 6
        color: Theme.alpha(Theme.khaki, 0.75)
        opacity: mouse.containsMouse && Media.canSeek ? 1 : 0

        Behavior on opacity {
            OpacityAnimator {
                duration: Theme.t100
            }
        }
    }

    Rectangle {
        visible: root.activeFocus
        anchors.fill: wave
        anchors.margins: -3
        color: "transparent"
        border.width: 1
        border.color: Theme.khaki
    }

    Tag {
        x: Math.max(-4, Math.min(root.width - width + 4, mouse.mouseX - width / 2))
        y: -height - 1
        z: 2
        text: Media.time(Math.max(0, Math.min(1, mouse.mouseX / Math.max(1, root.width))) * Media.length)
        shown: mouse.containsMouse && Media.canSeek
    }

    Ripple {
        id: ripple
        width: root.width
        height: root.waveHeight
        size: 44
    }

    MouseArea {
        id: mouse
        width: root.width
        height: root.waveHeight
        hoverEnabled: true
        cursorShape: Media.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: m => {
            if (!Media.canSeek)
                return;
            const p = Math.max(0, Math.min(1, m.x / width));
            ripple.burst(m.x, m.y);
            root.holdUntil = Date.now() + 1200;
            wave.glideTo(p, root.rate());
            Media.seek(p);
        }
    }

    Item {
        visible: root.showTimes
        y: root.waveHeight + 2
        width: root.width
        height: 16

        Txt {
            visible: !Media.live
            anchors.left: parent.left
            text: Media.time(Media.position)
            mono: true
            font.pixelSize: 10
            color: Theme.text3
        }
        Txt {
            visible: !Media.live
            anchors.right: parent.right
            text: Media.length > 0 ? Media.time(Media.length) : "—"
            mono: true
            font.pixelSize: 10
            color: Theme.text3
        }
        // A broadcast has no length: say so instead of 0:00.
        Row {
            visible: Media.live
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Rectangle {
                id: liveDot
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.badge

                SequentialAnimation on opacity {
                    running: Media.live && ShellState.panelOpen && Theme.k > 0
                    loops: Animation.Infinite
                    alwaysRunToEnd: true

                    NumberAnimation {
                        to: 0.35
                        duration: Math.round(700 * Theme.k)
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        to: 1
                        duration: Math.round(700 * Theme.k)
                        easing.type: Easing.InOutSine
                    }
                }
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: "LIVE"
                mono: true
                font.pixelSize: 10
                weight: Font.DemiBold
                color: Theme.badge
            }
        }
    }
}

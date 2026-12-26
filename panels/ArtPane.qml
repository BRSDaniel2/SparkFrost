pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import "../common"
import "../services"

// The picture half of the equalizer, as the game sets a character beside its
// menu: the game you play (its tall Steam picture) or the music (its cover
// over a blurred wash of itself), framed with corner ticks, dust drifting
// over it with the sound, now and then a gleam. Over its foot: what it is,
// the kind of game (which you can change) and the preset it suggests, with
// a button to apply it; nothing is applied on its own.
Item {
    id: root

    // What shows follows what plays now: a game in front or making sound,
    // else music that is playing, else a game left open, else the last
    // song. The pills choose for as long as the panel stays open.
    property string choice: ""
    readonly property string mode: {
        const game = Games.present, music = Media.present;
        if (root.choice === "game" && game)
            return "game";
        if (root.choice === "music" && music)
            return "music";
        if (game && Games.active)
            return "game";
        if (music && Media.anyPlaying)
            return "music";
        if (game)
            return "game";
        return music ? "music" : "none";
    }
    readonly property string source: root.mode === "game" ? Games.art : (root.mode === "music" ? Media.audibleArt.url : "")
    readonly property string fallback: root.mode === "game" ? Games.artFallback : (root.mode === "music" ? Media.audibleArt.fallback : "")
    Connections {
        target: ShellState
        function onPanelOpenChanged() {
            if (!ShellState.panelOpen)
                root.choice = "";
        }
    }
    readonly property string suggestion: root.mode === "game" ? Games.genre : ""
    property bool choosing: false

    // What the picture's edges wear (Settings → Sound): an engraved frame
    // moved by the sound, or a wave over its foot, the bar's or one of its
    // own; by itself, the frame in the Ryoku edition and the wave in the others.
    readonly property string edge: Settings.o.artEdge !== "auto" ? Settings.o.artEdge : (Theme.ryoku ? "frame" : "wave")
    readonly property bool framed: root.edge === "frame"
    readonly property bool waves: !root.framed && root.edge !== "none"

    clip: true

    onSourceChanged: {
        sheen.play();
        root.choosing = false;
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.deepest, 0.9)
    }

    // A wash of the picture behind it, blurred and darkened.
    Art {
        id: wash
        anchors.fill: parent
        source: root.source
        fallback: root.fallback
        loadHeight: 160
        play: false
        visible: false
        layer.enabled: true
    }
    MultiEffect {
        anchors.fill: parent
        source: wash
        visible: wash.ready
        blurEnabled: true
        blur: 1
        blurMax: 48
        brightness: -0.14
        saturation: 0.25
    }

    // The picture: a tall one fills the half; a square or wide one sits at
    // the top, full width.
    Art {
        id: picture
        readonly property bool tall: picture.ratio < 0.85
        x: 0
        y: 0
        width: root.width
        height: picture.tall ? root.height : Math.min(root.height * 0.72, root.width / Math.max(0.1, picture.ratio))
        source: root.source
        fallback: root.fallback
        // Twice the shown height: sharp on any screen.
        loadHeight: Math.max(320, root.height * 2)
        play: root.visible && ShellState.panelOpen
        opacity: picture.ready ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.t500
                easing.type: Easing.OutCubic
            }
        }
        Behavior on height {
            enabled: Theme.k > 0
            NumberAnimation {
                duration: Theme.t300
                easing.type: Easing.OutCubic
            }
        }
    }

    // Nothing running: the four-point star where the picture would be.
    Item {
        visible: root.mode === "none" || !picture.ready
        width: root.width
        height: root.height * 0.62

        Star {
            anchors.centerIn: parent
            size: Math.min(parent.width, parent.height) * 0.22
            stretchY: 1.6
            color: Theme.alpha(Theme.text1, 0.35)
            glow: 0.6
        }
    }

    // Dust over the picture, with the sound.
    Ambience {
        anchors.fill: parent
        visible: ShellState.panelOpen && root.mode !== "none" && root.waves
        mode: "stardust"
        levels: Cava.levels
        opacity: 0.55
    }

    // The foot fades into the panel so the words read over any picture.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.42
                color: "transparent"
            }
            GradientStop {
                position: 0.64
                color: Theme.alpha(Theme.deepest, 0.86)
            }
            GradientStop {
                position: 0.8
                color: Theme.alpha(Theme.deepest, 0.95)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.deepest, 0.98)
            }
        }
    }

    // The sound where the picture sinks into the dark.
    SoundWave {
        width: root.width
        height: Math.min(90, root.height * 0.2)
        y: Math.max(root.height * 0.36, foot.y - height + 2)
        visible: ShellState.panelOpen && root.mode !== "none" && root.waves
        sound: Sound
        ask: true
        look: root.edge === "wave" ? inPanel : root.edge
        fadeLen: 40
        lineY: stands ? height * 0.78 : height * 0.52
    }

    Sheen {
        id: sheen
        color: Qt.rgba(1, 0.97, 0.85, 0.12)
    }

    Loader {
        id: edge
        anchors.fill: parent
        active: root.framed
        sourceComponent: ArtEdge {}
    }

    // Frame and corner ticks.
    Rectangle {
        visible: !root.framed
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: Theme.hairline
    }
    Repeater {
        model: [[0, 0, 1, 1], [1, 0, -1, 1], [0, 1, 1, -1], [1, 1, -1, -1]]

        delegate: Item {
            id: tick
            required property var modelData
            visible: !root.framed
            x: tick.modelData[0] * (root.width - 1) + (tick.modelData[2] > 0 ? 4 : -4)
            y: tick.modelData[1] * (root.height - 1) + (tick.modelData[3] > 0 ? 4 : -4)

            Rectangle {
                x: tick.modelData[2] > 0 ? 0 : -13
                width: 14
                height: 1
                color: Theme.khaki
            }
            Rectangle {
                y: tick.modelData[3] > 0 ? 0 : -13
                width: 1
                height: 14
                color: Theme.khaki
            }
        }
    }

    // Game or music, when there are both.
    Row {
        visible: Games.present && Media.present
        x: root.framed ? (root.width - width) / 2 : 12
        y: root.framed ? 32 : 12
        spacing: 6

        Pill {
            implicitHeight: 22
            pad: 9
            icon: "gamepad"
            iconColor: root.mode === "game" ? Theme.select : Theme.gold
            value: I18n.t("game")
            active: root.mode === "game"
            onClicked: root.choice = "game"
        }
        Pill {
            implicitHeight: 22
            pad: 9
            icon: "music"
            iconColor: root.mode === "music" ? Theme.select : Theme.gold
            value: I18n.t("music")
            active: root.mode === "music"
            onClicked: root.choice = "music"
        }
    }

    // What it is.
    Column {
        id: foot
        x: root.framed ? 28 : 18
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.framed ? 28 : 18
        width: root.width - 2 * x
        spacing: 6

        Row {
            spacing: 7

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                rotation: 45
                antialiasing: true
                color: Theme.gold
            }
            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.mode === "game" ? (Games.store || I18n.t("game")).toUpperCase() : (root.mode === "music" && !Media.hidden ? (Media.site !== "" ? Media.site : Media.source).toUpperCase() : I18n.t("sound").toUpperCase())
                font.pixelSize: 11
                font.letterSpacing: 1.6
                weight: Font.DemiBold
                color: Theme.gold
            }
        }
        Txt {
            width: parent.width
            text: root.mode === "game" ? Games.name : (root.mode === "music" ? (Media.title || I18n.t("nothingPlaying")) : I18n.t("nothingRunning"))
            font.pixelSize: 21
            weight: Font.DemiBold
            wrapMode: Text.Wrap
            maximumLineCount: 2
            style: Text.Raised
            styleColor: Theme.alpha(Theme.deepest, 0.6)
        }
        Txt {
            visible: text !== ""
            width: parent.width
            text: root.mode === "game" ? (Games.genre !== "" ? I18n.t("eq_" + Games.genre) : I18n.t("unknownKind")) : (root.mode === "music" ? Media.artist : I18n.t("nothingRunningHint"))
            font.pixelSize: 13
            color: Theme.text2
            wrapMode: Text.Wrap
        }

        // The kind of game, yours to change.
        Row {
            visible: root.mode === "game"
            spacing: 6

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("gameKind")
                font.pixelSize: 12
                color: Theme.gold
            }
            Pill {
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 22
                pad: 9
                value: Games.genre !== "" ? I18n.t("eq_" + Games.genre) : I18n.t("choose")
                active: root.choosing
                onClicked: root.choosing = !root.choosing

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevronDown"
                    size: 12
                    color: Theme.text2
                    rotation: root.choosing ? 180 : 0

                    Behavior on rotation {
                        NumberAnimation {
                            duration: Theme.t300
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
        Flow {
            visible: root.choosing && root.mode === "game"
            width: parent.width
            spacing: 5

            Repeater {
                model: ["shooter", "moba", "rpg", "racing", "horror", "fighting", "rhythm", "mmo", "strategy", "survival"]

                delegate: Pill {
                    required property string modelData
                    implicitHeight: 22
                    pad: 8
                    value: I18n.t("eq_" + modelData)
                    active: Games.genre === modelData
                    onClicked: {
                        Games.setGenre(modelData);
                        root.choosing = false;
                    }
                }
            }
        }

        // The suggestion, never applied by itself.
        Row {
            visible: root.suggestion !== "" && Settings.o.eqPreset !== root.suggestion
            spacing: 8

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.t("recommended") + ": " + I18n.t("eq_" + root.suggestion)
                font.pixelSize: 12
                color: Theme.select
            }
            Pill {
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: 22
                pad: 9
                icon: "check"
                iconColor: Theme.select
                value: I18n.t("apply")
                onClicked: {
                    Eq.applyPreset(root.suggestion);
                    if (!Settings.o.eqEnabled)
                        Eq.setEnabled(true);
                    sheen.play();
                }
            }
        }
    }
}

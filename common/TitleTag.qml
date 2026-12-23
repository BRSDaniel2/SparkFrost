pragma ComponentBehavior: Bound

import QtQuick

// A title tag like the game's, drawn from a tag of the workshop (Tags.qml):
// its shape, colours, outline and glow, and its effects. One shader draws
// the tag and its surface effects (frost, sweep, sparks, pulse, flow,
// aurora, flame, orbit: tag.frag); the text can wave and glitch on top. Without a
// `design` it is the plain capsule in `tone`, as the six tone chips show.
//
// The effects move on the shared ambient clock, only while the tag is seen
// and has any (Theme.live: not in game mode, not at rest).
Item {
    id: root

    property string text: ""
    property string tone: "ice"
    // A tag from Tags (Tags.current, a template, a saved one); null is the
    // plain capsule in `tone`.
    property var design: null
    // False keeps it still (a chip in a long list).
    property bool animate: true

    readonly property var d: root.design ?? Tags.make({
        tone: root.tone
    })
    readonly property var colors: Tags.colorsOf(root.d)
    readonly property string shown: {
        const w = root.d.text !== "" ? root.d.text : root.text;
        return root.d.caps ? w.toLocaleUpperCase() : w;
    }
    // Its size, and the colour of its words.
    readonly property real zoom: Math.max(0.7, Math.min(1.6, (root.d.size ?? 100) / 100))
    readonly property color ink: /^#[0-9a-fA-F]{6}$/.test(root.d.ink ?? "") ? root.d.ink : "white"

    function amount(e) {
        const f = root.d.fx?.[e];
        return f && f.on ? Math.max(0, Math.min(1, (f.amount ?? 70) / 100)) : 0;
    }
    function speed(e) {
        return Math.max(0.1, (root.d.fx?.[e]?.speed ?? 100) / 100);
    }
    function tint(e) {
        const c = root.d.fx?.[e]?.color ?? "";
        return /^#[0-9a-fA-F]{6}$/.test(c) ? c : "transparent";
    }

    readonly property bool moving: root.visible && root.animate && Theme.live && Tags.anyMotion(root.d)
    property real stillT: 0
    readonly property real t: root.moving ? AmbientClock.t : root.stillT
    onMovingChanged: {
        AmbientClock.hold(root, root.moving);
        if (!root.moving)
            root.stillT = AmbientClock.t;
    }
    Component.onCompleted: AmbientClock.hold(root, root.moving)
    Component.onDestruction: AmbientClock.hold(root, false)

    // Room the shape needs at its ends, px each side.
    readonly property real ends: ({
            capsule: 12,
            ribbon: 20,
            diamond: 22,
            shard: 17,
            cut: 15,
            slant: 21,
            ticket: 20,
            crest: 16
        })[root.d.shape] ?? 12

    implicitWidth: row.implicitWidth + 2 * root.ends * root.zoom
    implicitHeight: Math.round(26 * root.zoom)

    // Without a graphics card no shader draws.
    Rectangle {
        anchors.fill: parent
        visible: GraphicsInfo.api === GraphicsInfo.Software
        radius: height / 2
        color: root.colors[0]
        border.width: 1
        border.color: root.colors[1]
    }
    ShaderEffect {
        id: plate
        readonly property real margin: 18
        x: -plate.margin
        y: -plate.margin
        width: root.width + 2 * plate.margin
        height: root.height + 2 * plate.margin

        readonly property vector2d size: Qt.vector2d(plate.width, plate.height)
        readonly property vector4d body: Qt.vector4d(plate.margin, plate.margin, root.width, root.height)
        readonly property real shape: Math.max(0, Tags.shapes.indexOf(root.d.shape))
        readonly property real t: root.t
        readonly property real outline: Math.max(0, Math.min(1, (root.d.outline ?? 45) / 100))
        readonly property real glow: Math.max(0, Math.min(1, (root.d.glow ?? 0) / 100))
        readonly property real seed: {
            let h = 0;
            const s = String(root.d.id || root.d.tone);
            for (let i = 0; i < s.length; i++)
                h = (h * 31 + s.charCodeAt(i)) % 997;
            return h / 997;
        }
        readonly property color deep: root.colors[0]
        readonly property color light: root.colors[1]
        readonly property vector4d fxA: Qt.vector4d(root.amount("frost"), root.amount("sweep"), root.amount("sparks"), root.amount("pulse"))
        readonly property vector4d fxB: Qt.vector4d(root.amount("flow"), root.amount("aurora"), root.amount("flame"), root.amount("orbit"))
        readonly property vector4d spA: Qt.vector4d(root.speed("frost"), root.speed("sweep"), root.speed("sparks"), root.speed("pulse"))
        readonly property vector4d spB: Qt.vector4d(root.speed("flow"), root.speed("aurora"), root.speed("flame"), root.speed("orbit"))
        readonly property color cFrost: root.tint("frost")
        readonly property color cSweep: root.tint("sweep")
        readonly property color cSparks: root.tint("sparks")
        readonly property color cPulse: root.tint("pulse")
        readonly property color cFlow: root.tint("flow")
        readonly property color cAurora: root.tint("aurora")
        readonly property color cFlame: root.tint("flame")
        readonly property color cOrbit: root.tint("orbit")

        fragmentShader: Qt.resolvedUrl("../shaders/tag.frag.qsb")
    }

    // Glitch: now and then (about every 2 s at speed 100) the text tears
    // for a moment into cyan and magenta, a few px apart.
    readonly property real glitchAmt: root.amount("glitch")
    readonly property real glitchNow: {
        if (root.glitchAmt <= 0)
            return 0;
        const k = Math.floor(root.t * root.speed("glitch") * 7);
        const r = Math.abs(Math.sin(k * 12.9898 + 78.233) * 43758.5453) % 1;
        return r > 0.88 ? (r - 0.88) / 0.12 : 0;
    }
    readonly property real tear: root.glitchNow > 0 ? (root.glitchNow - 0.5) * 6 * root.glitchAmt : 0

    // Wave: the letters rise and fall in turn.
    readonly property real waveAmt: root.amount("wave")

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Item {
            id: iconBox
            visible: root.d.icon !== "none" && !(root.d.icon === "emoji" && (root.d.emoji ?? "") === "") && !(root.d.icon === "image" && (root.d.image ?? "") === "")
            anchors.verticalCenter: parent.verticalCenter
            width: root.d.icon === "image" ? 16 * root.zoom : (root.d.icon === "emoji" ? emoji.implicitWidth : 11 * root.zoom)
            height: 16 * root.zoom

            Star {
                visible: root.d.icon === "star"
                anchors.centerIn: parent
                size: 11 * root.zoom
                stretchY: 1.3
                color: "white"
            }
            Txt {
                id: emoji
                visible: root.d.icon === "emoji"
                anchors.centerIn: parent
                text: root.d.emoji ?? ""
                font.pixelSize: 13 * root.zoom
            }
            Loader {
                active: root.d.icon === "image" && (root.d.image ?? "") !== ""
                anchors.fill: parent
                sourceComponent: Art {
                    source: String(root.d.image ?? "").startsWith("/") ? "file://" + encodeURI(root.d.image) : String(root.d.image ?? "")
                    loadHeight: 32
                    play: root.moving
                }
            }
        }

        Item {
            id: words
            anchors.verticalCenter: parent.verticalCenter
            width: plain.implicitWidth
            height: plain.implicitHeight

            // The text as one piece, unless it waves.
            Txt {
                id: plain
                opacity: root.waveAmt > 0 ? 0 : 1
                x: root.tear * 0.5
                text: root.shown
                color: root.ink
                weight: Font.DemiBold
                font.pixelSize: 12 * root.zoom
                font.letterSpacing: root.d.caps ? 1.2 : 0.3
                style: Text.Raised
                styleColor: Qt.rgba(0, 0, 0, 0.35)
            }
            // Letter by letter, each on its own beat of the wave.
            Row {
                visible: root.waveAmt > 0
                x: root.tear * 0.5
                Repeater {
                    model: root.waveAmt > 0 ? root.shown.split("") : []
                    Txt {
                        required property string modelData
                        required property int index
                        y: -2.6 * root.waveAmt * Math.sin(root.t * root.speed("wave") * 4.2 - index * 0.55)
                        text: modelData
                        color: root.ink
                        weight: Font.DemiBold
                        font.pixelSize: 12 * root.zoom
                        font.letterSpacing: root.d.caps ? 1.2 : 0.3
                        style: Text.Raised
                        styleColor: Qt.rgba(0, 0, 0, 0.35)
                    }
                }
            }
            // The tear: two coloured copies to either side.
            Txt {
                visible: root.glitchNow > 0
                x: -root.tear - 1
                text: root.shown
                color: "#5BF0FF"
                opacity: 0.75
                weight: Font.DemiBold
                font.pixelSize: 12 * root.zoom
                font.letterSpacing: root.d.caps ? 1.2 : 0.3
            }
            Txt {
                visible: root.glitchNow > 0
                x: root.tear + 1
                y: root.glitchNow > 0.5 ? 1 : -1
                text: root.shown
                color: "#FF4FD8"
                opacity: 0.7
                weight: Font.DemiBold
                font.pixelSize: 12 * root.zoom
                font.letterSpacing: root.d.caps ? 1.2 : 0.3
            }
        }
    }
}

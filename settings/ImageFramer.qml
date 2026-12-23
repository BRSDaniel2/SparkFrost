import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "../common"

// Arrange a picture before it is used: the banner in the portrait's arch or
// the avatar in its circle. The whole picture shows dimmed around the frame;
// drag it to move it, scroll or use the slider to enlarge it. Apply keeps the
// picture and its framing; Cancel leaves everything as it was.
Item {
    id: root

    // "banner" or "avatar"
    property string kind: "banner"
    property url source
    property var frame: root.centred()
    property bool shown: false

    signal applied(var frame)
    signal canceled

    function centred() {
        return {
            x: 0.5,
            y: 0.5,
            zoom: 1
        };
    }
    function open(kind, source, frame) {
        root.kind = kind;
        root.source = source;
        const f = frame ?? root.centred();
        root.frame = {
            x: Number(f.x ?? 0.5),
            y: Number(f.y ?? 0.5),
            zoom: Number(f.zoom ?? 1)
        };
        root.shown = true;
        keys.forceActiveFocus();
    }
    function finish(apply) {
        root.shown = false;
        if (apply)
            root.applied(root.frame);
        else
            root.canceled();
    }

    // The frame as the profile shows it, enlarged to work on.
    readonly property bool arch: root.kind === "banner"
    readonly property real boxW: root.arch ? 164 * 1.55 : 92 * 2.6
    readonly property real boxH: root.arch ? 214 * 1.55 : 92 * 2.6

    // The same placement as FramedArt.
    readonly property real ratio: dim.ready ? dim.ratio : 1
    readonly property bool wider: root.ratio > root.boxW / root.boxH
    readonly property real pictureWidth: (root.wider ? root.boxH * root.ratio : root.boxW) * Math.max(1, root.frame.zoom)
    readonly property real pictureHeight: (root.wider ? root.boxH : root.boxW / Math.max(0.001, root.ratio)) * Math.max(1, root.frame.zoom)
    function place(focus, box, size) {
        return Math.max(box - size, Math.min(0, box / 2 - focus * size));
    }
    // Keep the frame covered: the focus point may not bring an edge in.
    function bounded(x, y, zoom) {
        const z = Math.max(1, Math.min(4, zoom));
        const pw = (root.wider ? root.boxH * root.ratio : root.boxW) * z;
        const ph = (root.wider ? root.boxH : root.boxW / Math.max(0.001, root.ratio)) * z;
        const hx = root.boxW / 2 / pw, hy = root.boxH / 2 / ph;
        return {
            x: Math.max(hx, Math.min(1 - hx, x)),
            y: Math.max(hy, Math.min(1 - hy, y)),
            zoom: z
        };
    }
    function archPath(x, y, w, h, foot) {
        const r = w / 2;
        return `M ${x} ${y + r} A ${r} ${r} 0 0 1 ${x + w} ${y + r} L ${x + w} ${y + h - foot} Q ${x + w} ${y + h} ${x + w - foot} ${y + h} L ${x + foot} ${y + h} Q ${x} ${y + h} ${x} ${y + h - foot} Z`;
    }

    visible: opacity > 0.01
    opacity: root.shown ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.t200
        }
    }

    // Nothing behind it can be reached while it is open.
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0.02, 0.03, 0.05, 0.78)

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onWheel: wheel => wheel.accepted = true
        }
    }

    Rectangle {
        id: plate
        anchors.centerIn: parent
        width: Math.max(root.boxW + 140, 420)
        height: content.implicitHeight + 40
        color: Theme.panel
        border.width: 1
        border.color: Theme.hairline

        Column {
            id: content
            x: 20
            y: 20
            width: plate.width - 40
            spacing: 12

            Txt {
                text: I18n.t(root.arch ? "arrangeBanner" : "arrangeAvatar")
                font.pixelSize: 15
                weight: Font.DemiBold
                color: Theme.text1
            }
            Txt {
                width: parent.width
                text: I18n.t("arrangeHint")
                font.pixelSize: 11
                color: Theme.text3
                wrapMode: Text.Wrap
            }

            // The picture around the frame, dimmed, and inside it as it will show.
            Item {
                id: viewport
                width: parent.width
                height: root.boxH + 60
                clip: true

                Item {
                    id: box
                    anchors.centerIn: parent
                    width: root.boxW
                    height: root.boxH

                    Art {
                        id: dim
                        x: root.place(root.frame.x, root.boxW, root.pictureWidth)
                        y: root.place(root.frame.y, root.boxH, root.pictureHeight)
                        width: root.pictureWidth
                        height: root.pictureHeight
                        source: root.source
                        fillMode: Image.Stretch
                        loadHeight: Math.min(2048, 2 * root.pictureHeight)
                        play: root.shown
                        opacity: 0.3
                    }

                    Item {
                        anchors.fill: parent
                        layer.enabled: root.shown
                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: Frames.current ? ownMask : shapeMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1.0
                        }

                        FramedArt {
                            anchors.fill: parent
                            source: root.source
                            frame: root.frame
                            play: root.shown
                        }
                    }

                    FrameShape {
                        id: ownMask
                        anchors.fill: parent
                        visible: false
                        layer.enabled: !!Frames.current
                        design: Frames.current
                        face: !root.arch
                    }
                    Item {
                        id: shapeMask
                        anchors.fill: parent
                        visible: false
                        layer.enabled: true

                        Shape {
                            anchors.fill: parent
                            visible: root.arch
                            preferredRendererType: Shape.CurveRenderer

                            ShapePath {
                                strokeColor: "transparent"
                                fillColor: "white"
                                PathSvg {
                                    path: root.archPath(0, 0, root.boxW, root.boxH, 18)
                                }
                            }
                        }
                        Rectangle {
                            anchors.fill: parent
                            visible: !root.arch
                            radius: width / 2
                            color: "white"
                        }
                    }

                    // The frame's edge.
                    FrameShape {
                        anchors.fill: parent
                        visible: !!Frames.current
                        design: Frames.current
                        face: !root.arch
                        edge: 1
                        opacity: 0.8
                    }
                    Shape {
                        anchors.fill: parent
                        visible: root.arch && !Frames.current
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: Theme.gold
                            strokeWidth: 1.5
                            fillColor: "transparent"
                            PathSvg {
                                path: root.archPath(0.5, 0.5, root.boxW - 1, root.boxH - 1, 18)
                            }
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        visible: !root.arch && !Frames.current
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.warmGold
                    }
                }

                MouseArea {
                    id: drag
                    anchors.fill: parent
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    preventStealing: true
                    property point start
                    property var from: root.centred()

                    onPressed: m => {
                        drag.start = Qt.point(m.x, m.y);
                        drag.from = root.frame;
                    }
                    onPositionChanged: m => {
                        if (!pressed)
                            return;
                        root.frame = root.bounded(drag.from.x - (m.x - drag.start.x) / root.pictureWidth, drag.from.y - (m.y - drag.start.y) / root.pictureHeight, drag.from.zoom);
                    }
                    onWheel: wheel => {
                        const f = root.frame;
                        root.frame = root.bounded(f.x, f.y, f.zoom * Math.pow(1.1, wheel.angleDelta.y / 120));
                    }
                }
            }

            Row {
                spacing: 12

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("zoom")
                    font.pixelSize: 12
                    color: Theme.text2
                }
                Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(260, content.width - 140)
                    from: 1
                    to: 4
                    step: 0.05
                    value: root.frame.zoom
                    label: I18n.t("zoom")
                    readout: false
                    onMoved: v => {
                        const f = root.frame;
                        root.frame = root.bounded(f.x, f.y, v);
                    }
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.frame.zoom.toFixed(2) + "×"
                    mono: true
                    font.pixelSize: 11
                    color: Theme.text3
                }
            }

            Row {
                anchors.right: parent.right
                spacing: 8

                Btn {
                    text: I18n.t("reset")
                    onClicked: root.frame = root.centred()
                }
                Btn {
                    text: I18n.t("cancel")
                    onClicked: root.finish(false)
                }
                Btn {
                    text: I18n.t("apply")
                    onClicked: root.finish(true)
                }
            }
        }
    }

    // Arrows move it, + and − enlarge it, Enter keeps it, Esc leaves it.
    Item {
        id: keys
        focus: root.shown
        Keys.onPressed: event => {
            const f = root.frame, step = 0.02;
            if (event.key === Qt.Key_Escape)
                root.finish(false);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                root.finish(true);
            else if (event.key === Qt.Key_Left)
                root.frame = root.bounded(f.x - step, f.y, f.zoom);
            else if (event.key === Qt.Key_Right)
                root.frame = root.bounded(f.x + step, f.y, f.zoom);
            else if (event.key === Qt.Key_Up)
                root.frame = root.bounded(f.x, f.y - step, f.zoom);
            else if (event.key === Qt.Key_Down)
                root.frame = root.bounded(f.x, f.y + step, f.zoom);
            else if (event.key === Qt.Key_Plus || event.key === Qt.Key_Equal)
                root.frame = root.bounded(f.x, f.y, f.zoom * 1.1);
            else if (event.key === Qt.Key_Minus)
                root.frame = root.bounded(f.x, f.y, f.zoom / 1.1);
            else
                return;
            event.accepted = true;
        }
    }
}

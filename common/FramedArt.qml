import QtQuick

// A picture framed as you arranged it: it covers its box, enlarged by
// `frame.zoom` (1 = just covering), with the point `frame.x, frame.y` of the
// picture (0..1 each way) at the middle of the box, as far as it can be
// without showing an edge. GIFs and animated WebPs move (see Art).
Item {
    id: root

    property url source
    property var frame: ({
            x: 0.5,
            y: 0.5,
            zoom: 1
        })
    property bool play: true

    readonly property real zoom: Math.max(1, Number(root.frame?.zoom ?? 1) || 1)
    readonly property real ratio: art.ready ? art.ratio : 1
    readonly property bool wider: root.ratio > root.width / Math.max(1, root.height)
    // The picture's size: covering the box, times the zoom.
    readonly property real pictureWidth: (root.wider ? root.height * root.ratio : root.width) * root.zoom
    readonly property real pictureHeight: (root.wider ? root.height : root.width / Math.max(0.001, root.ratio)) * root.zoom

    function place(focus, box, size) {
        return Math.max(box - size, Math.min(0, box / 2 - focus * size));
    }

    Art {
        id: art
        x: root.place(Number(root.frame?.x ?? 0.5), root.width, root.pictureWidth)
        y: root.place(Number(root.frame?.y ?? 0.5), root.height, root.pictureHeight)
        width: root.pictureWidth
        height: root.pictureHeight
        source: root.source
        fillMode: Image.Stretch
        loadHeight: Math.min(2048, 2 * root.pictureHeight)
        play: root.play
    }
}

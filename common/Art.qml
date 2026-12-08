import QtQuick

// A picture that may move. It always loads as a still, scaled to the height
// it is shown at (loadHeight); when the file has several frames (a GIF, an
// animated WebP) and `play` allows, the moving version plays over the still.
// A still costs nothing once loaded; a moving one only while it plays.
Item {
    id: root

    property url source
    property int fillMode: Image.PreserveAspectCrop
    // Pixel height to decode the still at (twice the shown height is sharp
    // on any screen).
    property real loadHeight: 512
    // Callers pass false while nothing shows it (a closed panel).
    property bool play: true

    readonly property int status: still.status
    readonly property bool ready: still.status === Image.Ready
    readonly property bool animated: root.ready && still.frameCount > 1
    // Width over height of the picture itself, whatever box it sits in.
    readonly property real ratio: root.ready && still.implicitHeight > 0 ? still.implicitWidth / still.implicitHeight : 1

    Image {
        id: still
        anchors.fill: parent
        source: root.source
        fillMode: root.fillMode
        asynchronous: true
        cache: true
        smooth: true
        sourceSize.height: Math.max(1, Math.round(root.loadHeight))
    }

    Loader {
        anchors.fill: parent
        active: root.animated && root.play && Theme.k > 0

        sourceComponent: AnimatedImage {
            source: root.source
            fillMode: root.fillMode
            cache: true
            smooth: true
            playing: true
            // Like every other motion, it follows the speed setting.
            speed: Theme.k > 0 ? 1 / Theme.k : 1
        }
    }
}

import QtQuick
import QtQuick.Effects
import "../common"
import "../services"

// Album art with rounded corners; a quiet star when there is none.
Rectangle {
    id: root

    property int corner: Theme.rCtrl

    radius: root.corner
    color: Theme.raised

    Star {
        anchors.centerIn: parent
        visible: art.status !== Image.Ready
        size: Math.round(root.width * 0.3)
        color: Theme.text3
    }

    Image {
        id: art
        anchors.fill: parent
        source: Media.art
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        sourceSize.width: root.width * 2
        sourceSize.height: root.height * 2
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: art
        visible: art.status === Image.Ready
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
    }

    Rectangle {
        id: mask
        anchors.fill: parent
        radius: root.corner
        visible: false
        layer.enabled: true
    }
}

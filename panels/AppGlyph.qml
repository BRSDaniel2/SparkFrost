import QtQuick
import "../common"
import "../services"

// A program's icon from the icon theme; without one, its initial in a
// diamond. While the program makes sound a thin ring breathes around it.
Item {
    id: root

    property var node: null
    property real size: 24
    property bool live: false
    readonly property string path: Mixer.appIcon(root.node)

    implicitWidth: root.size
    implicitHeight: root.size

    Rectangle {
        anchors.centerIn: parent
        width: root.size + 8
        height: width
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Theme.alpha(Theme.accent, 0.7)
        opacity: 0
        scale: 0.8

        SequentialAnimation on opacity {
            running: root.live && root.visible && ShellState.panelOpen && Theme.k > 0
            loops: Animation.Infinite
            alwaysRunToEnd: true

            NumberAnimation {
                to: 0.9
                duration: Math.round(420 * Theme.k)
                easing.type: Easing.OutCubic
            }
            NumberAnimation {
                to: 0
                duration: Math.round(900 * Theme.k)
                easing.type: Easing.InCubic
            }
        }
        SequentialAnimation on scale {
            running: root.live && root.visible && ShellState.panelOpen && Theme.k > 0
            loops: Animation.Infinite
            alwaysRunToEnd: true

            NumberAnimation {
                from: 0.8
                to: 1.12
                duration: Math.round(1320 * Theme.k)
                easing.type: Easing.OutCubic
            }
        }
    }

    Image {
        anchors.fill: parent
        visible: root.path !== "" && status === Image.Ready
        source: root.path
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        asynchronous: true
        smooth: true
    }

    Item {
        anchors.fill: parent
        visible: root.path === ""

        Rectangle {
            anchors.centerIn: parent
            width: root.size * 0.74
            height: width
            rotation: 45
            antialiasing: true
            color: Theme.alpha(Theme.lift, 0.9)
            border.width: 1
            border.color: Theme.khaki
        }
        Txt {
            anchors.centerIn: parent
            text: Mixer.appName(root.node).slice(0, 1).toUpperCase()
            font.pixelSize: Math.round(root.size * 0.42)
            weight: Font.DemiBold
            color: Theme.select
        }
    }
}

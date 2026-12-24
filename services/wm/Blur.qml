import QtQuick
import Quickshell
import Quickshell.Wayland

// Asks the compositor to blur what is behind one plate of a window, through
// ext-background-effect (niri, KDE Plasma, COSMIC). common/Frosted.qml loads
// it by name, so a Quickshell without this module only loses the blur.
Scope {
    id: root

    property var window: null
    property Item plate: null
    property bool on: true
    property int radius: 12

    Region {
        id: region
        item: root.on ? root.plate : null
        radius: root.radius
    }
    onWindowChanged: if (root.window)
        root.window.BackgroundEffect.blurRegion = region
}

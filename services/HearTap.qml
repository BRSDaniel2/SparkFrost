import QtQuick
import Quickshell.Services.Pipewire
import "../common"

// The live peak of the device that plays, for the hearing dose
// (Hearing.qml loads it on demand, so where PwNodePeakMonitor does not
// exist only the dose is missing). `peak` is Quickshell's visual (cubic)
// value: the sample peak is its cube.
Item {
    id: root

    property var node: null
    property bool enabled: false
    readonly property real peak: monitor.peak

    PwNodePeakMonitor {
        id: monitor
        node: root.node
        enabled: root.enabled && root.node !== null
    }
}

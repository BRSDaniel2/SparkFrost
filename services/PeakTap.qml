import QtQuick
import Quickshell.Services.Pipewire
import "../common"

// The live peak of one node, for a meter in the mixer. Views load it on
// demand (Mixer.peakUrl), so where PwNodePeakMonitor does not exist only
// the meters are missing. It captures only while a panel is open.
Item {
    id: root

    property var node: null
    readonly property real peak: monitor.peak

    PwNodePeakMonitor {
        id: monitor
        node: root.node
        enabled: root.node !== null && ShellState.panelOpen
    }
}

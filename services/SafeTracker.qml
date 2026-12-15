import QtQuick
import Quickshell.Services.Pipewire

// A PwObjectTracker whose list changes only after the PipeWire event that
// changed it has returned.
//
// Quickshell 0.3.2 unbinds a node the moment it leaves the last tracker. A
// binding that drops it while one of that node's own events is being
// handled (its properties or info changing, a node coming or going) lets
// the event go on with what was just freed: a segfault inside
// node_demarshal_info, as on 13 December. A zero-length timer runs on a
// later turn of the event loop, when no PipeWire event is in progress.
QtObject {
    id: root

    property var objects: []

    onObjectsChanged: root.later.restart()
    Component.onCompleted: root.later.restart()

    property Timer later: Timer {
        interval: 0
        onTriggered: root.tracker.objects = root.objects.filter(o => o !== null && o !== undefined)
    }
    property PwObjectTracker tracker: PwObjectTracker {}
}

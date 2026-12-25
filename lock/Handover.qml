import QtQuick
import Quickshell
import Quickshell.Io

// Tells the shell how the lock stands, so that it has the same picture ready
// under it (desktop/Welcome.qml): "near" at the first key, "ok" once the
// password was right. Nothing about the password is in it, and nothing
// unlocks because of it.
Item {
    id: root

    function say(state) {
        file.setText(JSON.stringify({
            state: state,
            pid: Quickshell.processId,
            at: Date.now()
        }));
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/sparkfrost/lock.json"
        printErrors: false
        blockLoading: false
        atomicWrites: true
    }
}

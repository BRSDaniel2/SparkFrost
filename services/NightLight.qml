pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Warm screen through hyprsunset while it is on.
Singleton {
    id: root

    property bool on: false
    property int temperature: 4500
    property bool available: true

    Process {
        running: root.on && root.available
        command: ["sh", "-c", "command -v hyprsunset >/dev/null || exit 127; exec hyprsunset -t \"$1\"", "sh", String(root.temperature)]
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 127) {
                root.available = false;
                root.on = false;
            }
        }
    }
}

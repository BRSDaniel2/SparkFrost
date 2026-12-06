pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Warm screen. Inside Ryoku it is the shell's own night light, whose daemon
// owns the backend; on its own, hyprsunset while it is on.
Singleton {
    id: root

    readonly property bool bridged: Host.inRyoku
    readonly property bool active: root.bridged ? Host.ryoku.nightOn : root.ownOn
    readonly property bool available: root.bridged || root.ownAvailable

    function toggle() {
        if (root.bridged)
            Host.ryoku.toggleNight();
        else
            root.ownOn = !root.ownOn;
    }

    property bool ownOn: false
    property int temperature: 4500
    property bool ownAvailable: true

    Process {
        running: !root.bridged && root.ownOn && root.ownAvailable
        command: ["sh", "-c", "command -v hyprsunset >/dev/null || exit 127; exec hyprsunset -t \"$1\"", "sh", String(root.temperature)]
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 127) {
                root.ownAvailable = false;
                root.ownOn = false;
            }
        }
    }
}

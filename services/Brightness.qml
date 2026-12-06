pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../common"

// Backlight through brightnessctl. Desktops with external monitors usually
// have none, and the slider hides itself.
Singleton {
    id: root

    property bool available: false
    property real value: 0      // 0..1

    function set(v) {
        root.value = Math.max(0.01, Math.min(1, v));
        Quickshell.execDetached(["brightnessctl", "-q", "set", Math.round(root.value * 100) + "%"]);
    }

    Cmd {
        id: probe
    }

    Component.onCompleted: probe.run(["sh", "-c", "command -v brightnessctl >/dev/null && brightnessctl -m -c backlight info 2>/dev/null"], text => {
        // name,class,current,percent%,max
        const f = String(text).trim().split(",");
        if (f.length >= 4 && f[1] === "backlight") {
            root.available = true;
            root.value = parseInt(f[3]) / 100;
        }
    })
}

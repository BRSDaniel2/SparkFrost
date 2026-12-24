import QtQuick
import Quickshell

// Which compositor SparkFrost runs under on its own, from the variables each
// one sets. env() gives null, not "", for a variable that is not set.
//
// The user's service manager outlives a session, so after changing from one
// compositor to another the old one's variable can still be there. What the
// session calls itself decides first, then the variables.
QtObject {
    readonly property var marks: ({
            niri: Quickshell.env("NIRI_SOCKET"),
            sway: Quickshell.env("SWAYSOCK") || Quickshell.env("I3SOCK"),
            hyprland: Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE"),
            kde: "yes"
        })
    readonly property string kind: {
        const names = String(Quickshell.env("XDG_CURRENT_DESKTOP") ?? "").toLowerCase().split(":");
        for (const n of names) {
            // Sway's own family: SwayFX, scroll.
            const k = n === "swayfx" || n === "scroll" ? "sway" : n;
            if (marks[k])
                return k;
        }
        if (names.some(n => /^(labwc|river|wayfire|cosmic|mango|mangowc|dwl|miracle-wm|treeland|wlroots|phosh)$/.test(n)))
            return "other";
        return marks.niri ? "niri" : marks.sway ? "sway" : marks.hyprland ? "hyprland" : "other";
    }
}

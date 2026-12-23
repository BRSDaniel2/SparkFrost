import QtQuick
import Quickshell

// Which compositor SparkFrost runs under on its own, from the variables each
// one sets. env() gives null, not "", for a variable that is not set.
QtObject {
    readonly property string kind: Quickshell.env("NIRI_SOCKET") ? "niri" : (Quickshell.env("SWAYSOCK") || Quickshell.env("I3SOCK") ? "sway" : (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ? "hyprland" : "other"))
}

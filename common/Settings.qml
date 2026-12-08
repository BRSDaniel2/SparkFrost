pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Every user choice, saved to ~/.config/sparkfrost/settings.json.
// Edits to the file on disk are picked up live, and changes made in the
// settings window are written back right away.
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/sparkfrost"
    readonly property string path: root.dir + "/settings.json"
    property alias o: adapter

    readonly property list<real> eqFrequencies: [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    readonly property var eqPresets: ({
            "flat": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
            "bass": [6, 5, 4, 2, 0, 0, 0, 0, 0, 0],
            "treble": [0, 0, 0, 0, 0, 1, 2, 4, 5, 6],
            "vocal": [-2, -1, 0, 2, 4, 4, 3, 1, 0, -1],
            "pop": [-1, 1, 3, 4, 3, 0, -1, -1, 1, 2],
            "rock": [4, 3, 2, 0, -1, -1, 1, 2, 3, 4],
            "jazz": [3, 2, 1, 2, -1, -1, 0, 1, 2, 3],
            "classic": [4, 3, 2, 1, -1, -1, 0, 2, 3, 4]
        })

    function reset() {
        file.setText("{}");
        file.reload();
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.dir])

    Timer {
        id: firstWrite
        interval: 400
        onTriggered: file.writeAdapter()
    }

    FileView {
        id: file
        path: root.path
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                firstWrite.restart();
        }

        JsonAdapter {
            id: adapter

            property string language: "ro"
            property string font: ""

            // Appearance
            property real transparency: 45
            property int blur: 20
            property bool hyprBlur: true
            property real frost: 20
            property string accent: "ice"
            property string wallpaper: ""

            // Bar: "line" (resonance line), "band" (Terminal band) or
            // "shards" (crystal shards).
            property string barStyle: "line"
            property bool showSeconds: false
            property bool clock24: true
            property bool statCpu: true
            property bool statTemp: true
            property bool statRam: true
            property bool statGpu: true
            property bool statNet: true
            property string tempSensor: "cpu"

            // Sound reaction and equalizer
            property string reaction: "stardust"
            property real ambience: 60
            property bool lightSweep: true
            property bool wsNumbers: true
            property real sensitivity: 100
            property real smoothing: 60
            property bool eqEnabled: false
            property string eqPreset: "flat"
            property list<real> eqGains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
            property string eqRestoreSink: ""
            // Your own picture or GIF for a program that sends none (a game,
            // a call), by program: { "discord": "/path/to/picture.gif" }.
            property var programArt: ({})

            // Motion
            property real animSpeed: 100
            property bool openingStar: true
            property bool motion: true
            // Frames per second of the ambient layer (stardust, twinkle).
            property int ambientFps: 30

            // Identity, shown in the Terminal menu. Empty means a default:
            // the account name, ~/.face, a generated banner.
            property string profileName: ""
            property string avatar: ""
            property string banner: ""
            property string titleTag: ""
            property string tagTone: "ice"
            property string ribbon: ""
            property string bio: ""
            property string profileId: ""
            property var profileRows: [
                {
                    "label": "",
                    "value": "{uptime}"
                },
                {
                    "label": "",
                    "value": "{kernel}"
                }
            ]
            // Shortcuts in the Terminal grid: an icon, a label and either a
            // SparkFrost action ("settings", "cc", "media", "calendar",
            // "network", "lock", "power") or a shell command.
            property var shortcuts: [
                {
                    "icon": "terminal",
                    "label": "Terminal",
                    "run": "kitty"
                },
                {
                    "icon": "folder",
                    "label": "",
                    "run": "xdg-open ~"
                },
                {
                    "icon": "music",
                    "label": "",
                    "run": "media"
                },
                {
                    "icon": "cloudSun",
                    "label": "",
                    "run": "calendar"
                },
                {
                    "icon": "gear",
                    "label": "",
                    "run": "settings"
                },
                {
                    "icon": "lock",
                    "label": "",
                    "run": "lock"
                }
            ]

            // Weather
            property string city: "București"
            property real latitude: 44.4268
            property real longitude: 26.1025
            property string units: "c"

            // System
            property bool dnd: false
            property bool notifServer: true
        }
    }
}

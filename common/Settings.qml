pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../services/EqPresets.js" as Presets

// Every user choice, saved to ~/.config/sparkfrost/settings.json.
// Edits to the file on disk are picked up live, and changes made in the
// settings window are written back right away.
Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/sparkfrost"
    readonly property string path: root.dir + "/settings.json"
    property alias o: adapter

    // The presets themselves are in services/EqPresets.js.
    readonly property list<real> eqFrequencies: [31, 63, 125, 250, 500, 1000, 2000, 4000, 8000, 16000]

    function reset() {
        file.setText("{}");
        file.reload();
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", root.dir])

    // Choices saved by older versions, in today's terms: the competitive,
    // battle royale, tactical and hero shooter presets became "shooter",
    // and a named preset plays its curve as it is today (the values can
    // change from one version to the next); only "custom" keeps yours.
    function migrate() {
        const old = ["competitive", "battleRoyale", "tactical", "hero"];
        if (old.includes(adapter.eqPreset))
            adapter.eqPreset = "shooter";
        const p = Presets.byKey(adapter.eqPreset);
        if (p && p.gains) {
            const g = Array.from(adapter.eqGains);
            if (g.length !== p.gains.length || p.gains.some((v, i) => Math.abs(v - (Number(g[i]) || 0)) > 1e-9))
                adapter.eqGains = p.gains.slice();
        }
        const kinds = adapter.gameGenres ?? {};
        if (Object.keys(kinds).some(k => old.includes(kinds[k]))) {
            const next = {};
            for (const k of Object.keys(kinds))
                next[k] = old.includes(kinds[k]) ? "shooter" : kinds[k];
            adapter.gameGenres = next;
        }
    }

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
        onLoaded: root.migrate()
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
            // The colour for accent "custom", as #rrggbb.
            property string accentCustom: "#9be7eb"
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
            // Your own curve, the "custom" preset.
            property list<real> eqCustom: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
            // The kind of game you set for a game, by Steam id or name:
            // { "3513350": "rpg" }. Unset games use what GameList.js knows.
            property var gameGenres: ({})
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
            // How each picture sits in its frame: the point of the picture
            // (0..1) at the middle, and how much it is enlarged.
            property var avatarFrame: ({
                    x: 0.5,
                    y: 0.5,
                    zoom: 1
                })
            property var bannerFrame: ({
                    x: 0.5,
                    y: 0.5,
                    zoom: 1
                })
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

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import "GameList.js" as List
import "EqPresets.js" as Presets
import "../common"

// The game being played, for the equalizer: its name, its kind (a preset
// key, which you can change per game) and its picture from Steam's library.
//
// It is found from the window in front (a Proton game's window class is
// steam_app_<id>; executables, classes and, for game windows only, titles
// are matched against GameList.js), else from a program making sound whose
// process carries SteamAppId (only looked up while the sound panel is open).
// Nothing here changes the sound: the equalizer only recommends.
Singleton {
    id: root

    readonly property var toplevel: ToplevelManager.activeToplevel
    readonly property string windowClass: root.toplevel?.appId ?? ""
    readonly property string windowTitle: root.toplevel?.title ?? ""

    readonly property var focused: root.detect(root.windowClass, root.windowTitle, "", -1)
    // Any game whose window is open, in front or not: a panel opened over a
    // game takes the focus from it, and the game is still the one playing.
    // Titles are read only for windows that look like games, so other
    // windows retitling themselves cost nothing here.
    readonly property var opened: {
        const all = ToplevelManager.toplevels.values;
        for (let i = 0; i < all.length; i++) {
            const cls = all[i]?.appId ?? "";
            const looks = /^steam_app_|\.exe$|^wine|gamescope/i.test(cls);
            const g = root.detect(cls, looks ? (all[i]?.title ?? "") : "", "", -1);
            if (g)
                return g;
        }
        return null;
    }
    property var sounding: null
    readonly property var game: root.focused ?? root.opened ?? root.sounding
    readonly property bool present: root.game !== null
    // Played right now: in front, or making sound (not just a window left
    // open behind the music).
    readonly property bool active: root.focused !== null || root.sounding !== null

    // appid → { name, capsule, hero, header, logo }, from Steam's files.
    property var steam: ({})
    readonly property var info: root.game && root.game.appid > 0 ? (root.steam[root.game.appid] ?? ({})) : ({})

    readonly property string name: root.info.name || root.game?.name || ""
    // Yours if you set one for this game, else the known one.
    readonly property string genre: Presets.current(Settings.o.gameGenres?.[root.game?.key ?? ""] ?? (root.game?.genre ?? ""))
    // A tall picture suits the equalizer's half; the wide ones are fallbacks.
    readonly property string art: root.fileUrl(root.info.capsule || root.info.hero || root.info.header || "")
    readonly property string artFallback: root.fileUrl(root.info.header || root.info.hero || "")
    readonly property string hero: root.fileUrl(root.info.hero || "")
    readonly property string logo: root.fileUrl(root.info.logo || "")

    function fileUrl(path) {
        return path !== "" ? "file://" + encodeURI(path) : "";
    }

    // What a window or a process says about the game it is, or null.
    function detect(cls, title, exe, appid) {
        const id = appid > 0 ? appid : List.appIdFromClass(cls);
        // Window titles can say anything (a browser tab about a game), so
        // they count only for windows that look like games.
        const gameWindow = /^steam_app_|\.exe$|^wine|gamescope/i.test(cls);
        let g = id > 0 ? List.byAppId(id) : null;
        if (!g)
            g = List.byWords([exe, cls, gameWindow ? title : ""]);
        if (!g && !(id > 0))
            return null;
        const appId = id > 0 ? id : (g?.appid ?? 0);
        return {
            key: appId > 0 ? String(appId) : (g?.words?.[0] ?? String(cls).toLowerCase()),
            appid: appId,
            name: g?.name ?? (gameWindow ? title : ""),
            genre: g?.genre ?? ""
        };
    }

    // Choose the kind of game yourself; "" goes back to the known one.
    function setGenre(genre) {
        const key = root.game?.key ?? "";
        if (key === "")
            return;
        const all = Object.assign({}, Settings.o.gameGenres ?? {});
        if (genre === "")
            delete all[key];
        else
            all[key] = genre;
        Settings.o.gameGenres = all;
    }

    // Look up a Steam game's name and pictures once.
    function resolve(appid) {
        if (!(appid > 0) || root.steam[appid] !== undefined)
            return;
        root.steam = Object.assign({}, root.steam, {
            [appid]: {}
        });
        lookup.run(["sh", "-c", root.steamScript, "sh", String(appid)], text => {
            const v = {};
            for (const line of String(text).split("\n")) {
                const i = line.indexOf("=");
                if (i > 0)
                    v[line.slice(0, i)] = line.slice(i + 1);
            }
            root.steam = Object.assign({}, root.steam, {
                [appid]: v
            });
        });
    }

    onGameChanged: {
        if (root.game?.appid > 0)
            root.resolve(root.game.appid);
    }

    // Steam keeps games in several libraries and their pictures in a cache
    // that changed layout in 2024 (<id>_x.jpg, then <id>/x.jpg); Flatpak
    // Steam lives elsewhere again. Prints name=, capsule=, hero=, header=,
    // logo= lines.
    readonly property string steamScript: "appid=$1\n" + "for root in \"$HOME/.local/share/Steam\" \"$HOME/.steam/steam\" \"$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam\" \"$HOME/.var/app/com.valvesoftware.Steam/data/Steam\"; do\n" + "  [ -d \"$root/steamapps\" ] || continue\n" + "  name=$( { printf '%s\\n' \"$root/steamapps\"; [ -f \"$root/steamapps/libraryfolders.vdf\" ] && sed -n 's/^[[:space:]]*\"path\"[[:space:]]*\"\\(.*\\)\"[[:space:]]*$/\\1\\/steamapps/p' \"$root/steamapps/libraryfolders.vdf\"; } | while IFS= read -r lib; do f=\"$lib/appmanifest_$appid.acf\"; if [ -f \"$f\" ]; then sed -n 's/^[[:space:]]*\"name\"[[:space:]]*\"\\(.*\\)\"[[:space:]]*$/\\1/p' \"$f\" | head -n1; break; fi; done )\n" + "  c=\"$root/appcache/librarycache\"\n" + "  pick() { ext=$1; shift; for kind in \"$@\"; do for f in \"$c/${appid}_$kind.$ext\" \"$c/$appid/$kind.$ext\"; do [ -f \"$f\" ] && { printf '%s' \"$f\"; return; }; done; f=$(find \"$c/$appid\" -maxdepth 2 -name \"$kind*.$ext\" 2>/dev/null | head -n1); [ -n \"$f\" ] && { printf '%s' \"$f\"; return; }; done; }\n" + "  printf 'name=%s\\ncapsule=%s\\nhero=%s\\nheader=%s\\nlogo=%s\\n' \"$name\" \"$(pick jpg library_600x900 library_capsule)\" \"$(pick jpg library_hero)\" \"$(pick jpg header library_header)\" \"$(pick png logo)\"\n" + "  exit 0\n" + "done\n"

    // While the sound panel is open, programs making sound are asked (once
    // per process) whether Steam started them.
    property var askedPids: ({})
    readonly property var pids: {
        if (!Mixer.active)
            return [];
        const out = [];
        for (const s of Mixer.streams) {
            const pid = Number(s.properties?.["application.process.id"] ?? 0);
            if (pid > 0)
                out.push(pid);
        }
        return out;
    }
    onPidsChanged: {
        const fresh = root.pids.filter(p => root.askedPids[p] === undefined);
        if (fresh.length === 0) {
            root.pickSounding();
            return;
        }
        const asked = Object.assign({}, root.askedPids);
        for (const p of fresh)
            asked[p] = 0;
        root.askedPids = asked;
        envs.run(["sh", "-c", "for p in \"$@\"; do id=$(tr '\\0' '\\n' < /proc/$p/environ 2>/dev/null | sed -n 's/^SteamAppId=//p' | head -n1); [ -n \"$id\" ] && echo \"$p $id\"; done", "sh", ...fresh.map(String)], text => {
            const asked2 = Object.assign({}, root.askedPids);
            for (const line of String(text).split("\n")) {
                const [p, id] = line.trim().split(" ");
                if (p && Number(id) > 0 && Number(id) < 2147483647)
                    asked2[Number(p)] = Number(id);
            }
            root.askedPids = asked2;
            root.pickSounding();
        });
    }
    // The first program making sound that is a game: by Steam id, else by
    // its executable.
    function pickSounding() {
        for (const s of Mixer.streams) {
            const p = s.properties ?? {};
            const pid = Number(p["application.process.id"] ?? 0);
            const id = root.askedPids[pid] ?? 0;
            const g = root.detect("", "", p["application.process.binary"] ?? "", id);
            if (g) {
                root.sounding = g;
                return;
            }
        }
        root.sounding = null;
    }

    Cmd {
        id: lookup
    }
    Cmd {
        id: envs
    }
}

import QtQuick
import "../common"

// Videos and Wallpaper Engine for the picture browser, all on this computer:
// no Steam account, no key, nothing asked from the web.
//  - look(): the wallpapers Steam has already downloaded, found where Ryogami
//    (Ryoku's wallpaper app) is set to look, else through Steam's own list of
//    libraries, or in the folder set in Settings → Identity;
//  - thumb(): a still of a video, kept in the cache;
//  - ready(): a video as a moving picture (its first 12 seconds, 540 lines
//    high), made once with ffmpeg and kept in ~/.cache/sparkfrost/moving.
Item {
    id: root

    // [{ path, title, kind: "video"|"scene"|"web"|"", preview, file }]
    property var walls: []
    property bool looked: false
    property bool looking: false
    // 0 idle, 1 a video is being prepared, 2 it could not be.
    property int preparing: 0
    // Bumped when a still is ready.
    property int thumbSerial: 0
    property var thumbs: ({})
    property var wanted: []
    property bool drawing: false

    function isClip(path) {
        return /\.(mp4|webm|mkv|mov|m4v|avi)$/i.test(String(path));
    }

    function look() {
        root.looking = true;
        lister.run(["sh", "-c", root.lookScript, "sh", Settings.o.weFolder], text => {
            const list = [];
            for (const part of String(text).split("\x1e")) {
                const i = part.indexOf("\n");
                if (i <= 0)
                    continue;
                const dir = part.slice(0, i);
                let doc = null;
                try {
                    doc = JSON.parse(part.slice(i + 1).replace(/^\uFEFF/, ""));
                } catch (e) {
                    continue;
                }
                const inside = f => typeof f === "string" && f !== "" && !f.startsWith("/") && !f.split(/[\\/]/).includes("..") ? dir + "/" + f : "";
                const preview = inside(doc?.preview);
                const kind = String(doc?.type ?? "").toLowerCase();
                const file = kind === "video" ? inside(doc.file) : "";
                if (preview === "" && file === "")
                    continue;
                list.push({
                    path: dir,
                    title: String(doc.title ?? dir.split("/").pop()).trim(),
                    kind: ["video", "scene", "web"].includes(kind) ? kind : "",
                    preview: preview,
                    file: root.isClip(file) ? file : ""
                });
            }
            root.walls = list;
            root.looked = true;
            root.looking = false;
        });
    }
    // Ryogami's own keys are read from its file; a folder may be given as
    // the wallpapers' own, a Steam library, or Steam itself.
    readonly property string lookScript: `
conf="\${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/ryogami.json"
key() { [ -r "$conf" ] && sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\\([^"]*\\)".*/\\1/p' "$conf" | head -n1 | sed "s|^~|$HOME|"; }
steams() { printf '%s\\n' "$(key steam)" "$HOME/.local/share/Steam" "$HOME/.steam/steam" "$HOME/.steam/debian-installation" "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" "$HOME/.var/app/com.valvesoftware.Steam/data/Steam" "$HOME/snap/steam/common/.local/share/Steam"; }
places() {
  printf '%s\\n' "$1" "$(key steamWorkshop)"
  steams | while IFS= read -r s; do
    [ -n "$s" ] && [ -d "$s" ] || continue
    printf '%s\\n' "$s"
    for v in "$s/steamapps/libraryfolders.vdf" "$s/config/libraryfolders.vdf"; do
      [ -f "$v" ] && sed -n 's/^[[:space:]]*"path"[[:space:]]*"\\(.*\\)"[[:space:]]*$/\\1/p' "$v"
    done
  done
}
places "$(printf '%s' "$1" | sed "s|^~|$HOME|")" | while IFS= read -r p; do
  [ -n "$p" ] && [ -d "$p" ] || continue
  for d in "$p" "$p/431960" "$p/content/431960" "$p/workshop/content/431960" "$p/steamapps/workshop/content/431960" "$p/steamapps/common/wallpaper_engine/projects/myprojects"; do
    for j in "$d"/*/project.json; do [ -f "$j" ] && readlink -f "$d"; break; done
  done
done | awk '!seen[$0]++' | while IFS= read -r d; do
  ls -t "$d"/*/project.json 2>/dev/null
done | head -n 600 | while IFS= read -r j; do
  printf '%s\\n' "\${j%/project.json}"; head -c 200000 "$j"; printf '\\036'
done
`

    function thumb(path) {
        root.thumbSerial;
        const known = root.thumbs[path];
        return known ? "file://" + known.split("/").map(encodeURIComponent).join("/") : "";
    }
    function want(path) {
        if (root.thumbs[path] !== undefined || root.wanted.includes(path))
            return;
        root.wanted.push(path);
        root.draw();
    }
    function draw() {
        if (root.drawing || root.wanted.length === 0)
            return;
        const path = root.wanted.shift();
        root.drawing = true;
        drawer.run(["sh", "-c", root.keepScript + `
out="$d/$k.jpg"
if [ ! -s "$out" ]; then
  for at in 1 0; do nice ffmpeg -nostdin -v error -y -ss $at -i "$src" -frames:v 1 -vf "scale=-2:240" "$d/.$k.jpg" </dev/null 2>/dev/null; [ -s "$d/.$k.jpg" ] && { mv "$d/.$k.jpg" "$out"; break; }; done
fi
[ -s "$out" ] && printf '%s' "$out"
`, "sh", path, "thumbs"], text => {
            root.thumbs[path] = String(text).trim();
            root.thumbSerial++;
            root.drawing = false;
            Qt.callLater(root.draw);
        });
    }
    // Where this file's copy is kept: named by its path, size and age.
    readonly property string keepScript: `
src=$1; d="\${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/$2"
[ -f "$src" ] || exit 0
command -v ffmpeg >/dev/null || exit 0
mkdir -p "$d" || exit 0
k=$(stat -L -c '%n %s %Y' "$src" | md5sum | cut -c1-20)
`
    // cb gets the moving picture's path.
    function ready(path, cb) {
        root.preparing = 1;
        maker.run(["sh", "-c", root.keepScript + `
for e in webp gif; do [ -s "$d/$k.$e" ] && { printf '%s' "$d/$k.$e"; exit 0; }; done
if nice ffmpeg -nostdin -v error -y -t 12 -i "$src" -an -vf "fps=20,scale=-2:'min(540,ih)'" -c:v libwebp_anim -quality 80 -compression_level 2 -loop 0 -f webp "$d/.$k.webp" 2>/dev/null && [ -s "$d/.$k.webp" ]; then
  mv "$d/.$k.webp" "$d/$k.webp"; printf '%s' "$d/$k.webp"
elif nice ffmpeg -nostdin -v error -y -t 8 -i "$src" -an -vf "fps=15,scale=-2:'min(360,ih)',split[a][b];[a]palettegen[p];[b][p]paletteuse" -loop 0 -f gif "$d/.$k.gif" 2>/dev/null && [ -s "$d/.$k.gif" ]; then
  mv "$d/.$k.gif" "$d/$k.gif"; printf '%s' "$d/$k.gif"
fi
`, "sh", path, "moving"], text => {
            const made = String(text).trim();
            root.preparing = made === "" ? 2 : 0;
            if (made !== "")
                cb(made);
        });
    }

    Cmd {
        id: lister
    }
    Cmd {
        id: drawer
    }
    Cmd {
        id: maker
    }
}

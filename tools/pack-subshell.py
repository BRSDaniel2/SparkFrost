#!/usr/bin/env python3
"""Build SparkFrost as a Ryoku subshell: one folder, as RyoStore wants it.

    <out>/sparkfrost/item.toml      what the store shows and how Ryoku loads it
    <out>/sparkfrost/qml/Scene.qml  the entry, with everything it imports
    <out>/sparkfrost/README.md, LICENSE, PROVENANCE.txt, preview.webp, screenshots/

Ryoku replaced its `barstyles` store category with `subshells`; this writes the
new layout. Check and install the folder with the store's own command:

    ryostore test <out>/sparkfrost

tools/ryoku-install.sh runs both steps.
"""

import argparse
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ID = "sparkfrost"
MARK = ".sparkfrost-pack"

# What the shell itself is made of; everything else stays in the repository.
PARTS = ["Scene.qml", "assets", "bar", "common", "desktop", "guide", "launcher", "lock", "notifications", "panels", "power", "services", "settings", "shaders", "windows"]
# Only for SparkFrost on its own: inside Ryoku, Ryoku's Wm speaks for every
# compositor (services/wm/RyokuWm.qml).
SKIP = {f"services/wm/{name}.qml" for name in ("Blur", "Detect", "GenericWm", "HyprlandWm", "KdeWm", "NiriWm", "SwayWm")}
# Text Ryoku refuses on niri and Wayfire, even in a comment.
FOREIGN = [b"hyprctl", b"HYPRLAND_INSTANCE_SIGNATURE", b".socket.sock", b".socket2.sock", b"Quickshell.Hyprland", b"NIRI_SOCKET", b"SWAYSOCK", b"Quickshell.I3"]


def toml(value):
    # A JSON string or list of strings is also valid TOML.
    return json.dumps(value, ensure_ascii=False)


def item_toml(entry):
    lines = [f"{key} = {toml(entry[key])}" for key in ("id", "name", "version", "summary", "description", "license", "ryoku")]
    lines += [
        f"authors = {toml([entry['author']])}",
        f"tags = {toml(entry['tags'])}",
        f"upstream = {toml(entry['upstream'])}",
        f"accent = {toml(entry['accent'])}",
        f"surface = {toml(entry['surface'])}",
        'preview = "preview.webp"',
        f"screenshots = {toml(entry['screenshots'])}",
        "",
        "[access]",
        *[f"{key} = {toml(text)}" for key, text in entry.get("access", {}).items()],
        "",
        "[shell]",
        'entry = "qml/Scene.qml"',
        "standaloneBar = true",
        'settingsWindow = "qml/settings/Main.qml"',
        'frameHost = "each"',
        'owns = ["notifications"]',
        "modules = []",
        # common/Settings.qml names your own settings.json, which RyoStore's
        # check cannot tell from the launcher's file of the same name.
        'shared = ["qml/launcher/settings.json"]',
        "",
        "[shell.settings]",
        'ipc = "sparkfrost"',
        'call = "settings"',
        "args = []",
        "",
        "[[provides.launcher]]",
        f'id = "{ID}"',
        'name = "SparkFrost"',
        'description = "Apps, games with their covers, open windows and actions on a crystal plate, with the picked thing in full beside them."',
        'entry = "qml/launcher/Main.qml"',
        "",
        "[[provides.overview]]",
        f'id = "{ID}-windows"',
        'name = "SparkFrost"',
        'description = "Every open window with its own picture, by workspace; the page runs down as ink, or grows down as ice."',
        'entry = "qml/windows/Main.qml"',
        "",
        "[[provides.powerMenu]]",
        f'id = "{ID}-power"',
        'name = "SparkFrost"',
        'description = "Lock, sleep, log out, restart and shut down as seals of ice, or of ink with a red sun; what ends the session asks twice."',
        'entry = "qml/power/Main.qml"',
        "",
        "[[provides.lockscreen]]",
        f'id = "{ID}-lock"',
        'name = "SparkFrost"',
        'description = "Aurora and ice, or a red sun over the sea, round a large clock; after the password it shatters, or a katana cuts it down. Inside Ryoku\'s own lock."',
        'entry = "qml/lock/Main.qml"',
        "",
        "[[provides.preset]]",
        f'id = "{ID}-default"',
        'name = "SparkFrost"',
        f'file = "data/presets/{ID}-default.json"',
        "",
    ]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description="Build SparkFrost as a Ryoku subshell folder.")
    parser.add_argument("--out", required=True, help="folder to write sparkfrost/ in, outside this repository")
    out = Path(parser.parse_args().out).expanduser().resolve()
    home = Path.home()
    for owned in (ROOT, home / ".config", home / ".local/share/ryoku", home / ".local/state/ryoku", home / ".cache/ryoku"):
        if out == owned or owned in out.parents:
            sys.exit(f"{out} is inside {owned}; pick another folder")

    item = out / ID
    if item.exists():
        # Replace only a folder this script made.
        if not (out / MARK).exists():
            sys.exit(f"{item} exists and was not made by this script; pick another folder")
        shutil.rmtree(item)
    (item / "qml").mkdir(parents=True)
    (out / MARK).write_text("made by tools/pack-subshell.py\n")

    entry = json.loads((ROOT / "tools/store-entry.json").read_text(encoding="utf-8"))
    count = 0
    for part in PARTS:
        base = ROOT / part
        for path in [base] if base.is_file() else sorted(base.rglob("*")):
            rel = path.relative_to(ROOT).as_posix()
            if path.is_symlink():
                sys.exit(f"refusing symlink {rel}")
            if not path.is_file() or rel in SKIP or "__pycache__" in rel or path.name.startswith("."):
                continue
            data = path.read_bytes()
            if path.suffix in {".qml", ".js", ".sh", ".py", ".json", ""} and any(word in data for word in FOREIGN):
                sys.exit(f"{rel} holds Hyprland-only text; Ryoku would refuse it on niri and Wayfire")
            target = item / "qml" / rel
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(path, target)
            count += 1

    for name in ("LICENSE", "PROVENANCE.txt"):
        shutil.copy(ROOT / name, item / name)
    shutil.copy(ROOT / "tools/subshell/README.md", item / "README.md")
    shutil.copy(ROOT / entry["preview"], item / "preview.webp")
    for name in entry["screenshots"]:
        (item / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy(ROOT / "tools/subshell" / name, item / name)
    preset = item / "data/presets" / f"{ID}-default.json"
    preset.parent.mkdir(parents=True)
    # "Use" in Ryoku Settings picks every part of ours at once, and picking
    # another desktop there puts its own parts back.
    parts = {"bar": ID, "launcher": ID, "lockscreen": f"{ID}-lock", "overview": f"{ID}-windows", "powerMenu": f"{ID}-power"}
    preset.write_text(json.dumps({"components": parts, "settings": {}}, indent=2) + "\n")
    (item / "item.toml").write_text(item_toml(entry), encoding="utf-8")
    print(f"sparkfrost {entry['version']}: {count} files in {item}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Build a local RyoStore source tree that lists SparkFrost.

RyoStore installs a bar style only from a registry, so this writes one in the
same shape as the ryoku-dev/ryostore repository:

    <out>/barstyles/registry.json
    <out>/barstyles/sparkfrost/manifest.json
    <out>/barstyles/sparkfrost/<the style's files>

Point the store at it for one install, and the store's own transaction puts
SparkFrost in place with a receipt, so Ryoku Settings > Bar Studio lists it:

    RYOSTORE_BASE=file://<out> ryostore install barstyles sparkfrost

tools/ryoku-install.sh runs both steps. The same folder is what a pull
request to ryoku-dev/ryostore would add.
"""

import argparse
import datetime
import hashlib
import json
import shutil
import stat
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATEGORY = "barstyles"

# Development helpers that stay out of the product.
SKIP_TOP = {"tools", "docs", "run.sh", "shell.qml"}
# The compositor backends SparkFrost uses only on its own. Inside Ryoku it
# talks to Ryoku's neutral Wm (services/wm/RyokuWm.qml) on every compositor.
SKIP_FILES = {"services/wm/HyprlandWm.qml"}
# What Ryoku's compatibility check (ryoku/wm/compat.go) looks for: a store
# item holding any of it is refused on niri and Wayfire. The package must
# hold none, not even in a comment.
FOREIGN = [b"hyprctl", b"HYPRLAND_INSTANCE_SIGNATURE", b".socket.sock", b".socket2.sock", b"Quickshell.Hyprland"]
SCANNED = {".qml", ".js", ".sh", ".py", ".json", ""}
# Store art: listed so the store can show it, never installed.
ART = {"assets/preview.png"}


def product_files():
    found = []
    for path in sorted(ROOT.rglob("*")):
        rel = path.relative_to(ROOT).as_posix()
        parts = rel.split("/")
        if parts[0] in SKIP_TOP or rel in SKIP_FILES or "__pycache__" in parts:
            continue
        if any(part.startswith(".") for part in parts):
            continue
        if path.is_symlink():
            sys.exit(f"refusing symlink {rel}")
        if path.is_file():
            found.append((rel, path))
    return found


def encode(value):
    return (json.dumps(value, indent=2, ensure_ascii=False) + "\n").encode()


def refuse_owned(out):
    home = Path.home()
    owned = [
        home / ".local" / "share" / "ryoku",
        home / ".local" / "state" / "ryoku",
        home / ".cache" / "ryoku",
        home / ".config",
    ]
    for root in owned:
        if out == root or root in out.parents:
            sys.exit(f"{out} is inside {root}, which Ryoku owns; pick another folder")
    if out == ROOT or ROOT in out.parents:
        sys.exit("write the store tree outside the SparkFrost folder")


def main():
    parser = argparse.ArgumentParser(description="Build a local RyoStore source tree for SparkFrost.")
    parser.add_argument("--out", required=True, help="the local store root to write")
    args = parser.parse_args()

    out = Path(args.out).expanduser().resolve()
    refuse_owned(out)

    entry = json.loads((ROOT / "tools" / "store-entry.json").read_text(encoding="utf-8"))
    product_id = entry["id"]
    product = out / CATEGORY / product_id
    if product.exists():
        shutil.rmtree(product)
    product.mkdir(parents=True)

    files = []
    foreign = []
    for rel, path in product_files():
        data = path.read_bytes()
        if path.suffix in SCANNED and any(n in data for n in FOREIGN):
            foreign.append(rel)
        target = product / rel
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)
        executable = path.stat().st_mode & (stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
        files.append({
            "source": rel,
            "destination": rel,
            "mode": "0755" if executable else "0644",
            "size": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
            "install": rel not in ART,
        })

    if foreign:
        sys.exit("Hyprland-only text in the package (Ryoku would refuse it on niri and Wayfire): " + ", ".join(foreign))

    sources = {f["source"] for f in files}
    if "Scene.qml" not in sources:
        sys.exit("Scene.qml is missing")
    for art in [entry["preview"], *entry["screenshots"]]:
        if art not in sources:
            sys.exit(f"{art} is missing")

    manifest = encode({
        "schema": 1,
        "id": product_id,
        "category": CATEGORY,
        "version": entry["version"],
        "destination": f"ryoku/{CATEGORY}/{product_id}",
        "files": files,
    })
    (product / "manifest.json").write_bytes(manifest)

    row = {
        "id": product_id,
        "name": entry["name"],
        "version": entry["version"],
        "path": f"{CATEGORY}/{product_id}",
        "author": entry["author"],
        "upstream": entry["upstream"],
        "summary": entry["summary"],
        "description": entry["description"],
        "tags": entry["tags"],
        "accent": entry["accent"],
        "surface": entry["surface"],
        "preview": entry["preview"],
        "screenshots": entry["screenshots"],
        "manifest": "manifest.json",
        "manifestSha256": hashlib.sha256(manifest).hexdigest(),
        "lastUpdated": datetime.date.today().isoformat(),
        "official": False,
        "license": entry["license"],
    }
    # Every compositor Ryoku runs, unless the entry names one.
    if entry.get("windowManager"):
        row["windowManager"] = entry["windowManager"]
        row["windowManagerReason"] = entry.get("windowManagerReason", "")
    (out / CATEGORY / "registry.json").write_bytes(encode({"schema": 1, CATEGORY: [row]}))

    installed = sum(1 for f in files if f["install"])
    print(f"{product_id} {entry['version']}: {installed} files to install, store tree at {out}")


if __name__ == "__main__":
    main()

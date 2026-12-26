#!/bin/sh
# Install or update SparkFrost in Ryoku as a subshell, with RyoStore's own
# checker: it builds the folder, checks it, and installs it with a receipt.
#
#   tools/ryoku-install.sh           install, or update after a change
#   tools/ryoku-install.sh --check   only check; changes nothing in Ryoku
#   tools/ryoku-install.sh --use     and wear it: the bar, the launcher, the lock
#                                    screen, the windows page and the settings
#                                    (SUPER + .) become SparkFrost's
#   tools/ryoku-install.sh --remove  take it out; the desktop you had before
#                                    --use comes back, part by part
#
# Nothing of Ryoku's is deleted or edited: which part is worn is a choice in
# ~/.config/ryoku, and only those choices are written here. Picking another
# desktop in Ryoku Settings > Desktop > Subshells works at any time too.
set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
out="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/subshell"
conf="${XDG_CONFIG_HOME:-$HOME/.config}/ryoku"
kept="${XDG_STATE_HOME:-$HOME/.local/state}/sparkfrost/ryoku-before.json"

# The choices --use is about to change, noted once; and put back by --remove.
choices() { # keep | back
    python3 -I - "$1" "$conf" "$kept" <<'PY'
import json, os, sys, tempfile
what, conf, kept = sys.argv[1:]
shell_path, launcher_path = os.path.join(conf, "shell.json"), os.path.join(conf, "launcher.json")

def read(path):
    try:
        with open(path, encoding="utf-8") as f:
            value = json.load(f)
        return value if isinstance(value, dict) else {}
    except FileNotFoundError:
        return {}

def write(path, value):
    path = os.path.realpath(path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    fd, new = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".sparkfrost-")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        json.dump(value, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.chmod(new, os.stat(path).st_mode & 0o777 if os.path.exists(path) else 0o600)
    os.replace(new, path)

ours = lambda v: isinstance(v, str) and (v == "sparkfrost" or v.startswith("sparkfrost-"))
shell, launcher = read(shell_path), read(launcher_path)
worn = [shell.get("subshell"), shell.get("barStyle"), launcher.get("variant"), *(shell.get("designs") or {}).values()]
if what == "keep":
    # Already ours in part: what was there before is not known any more.
    if any(map(ours, worn)):
        sys.exit(0)
    note = {k: shell[k] for k in ("subshell", "barStyle", "designs") if k in shell}
    if "variant" in launcher:
        note["variant"] = launcher["variant"]
    write(kept, note)
    sys.exit(0)

note = read(kept)
if not note:
    sys.exit(3)
# Only the parts that are still ours; one you have changed since stays.
for key in ("subshell", "barStyle"):
    if ours(shell.get(key)):
        if key in note:
            shell[key] = note[key]
        else:
            shell.pop(key)
designs, before = dict(shell.get("designs") or {}), note.get("designs") or {}
for key in [k for k, v in designs.items() if ours(v)]:
    if key in before:
        designs[key] = before[key]
    else:
        designs.pop(key)
if "designs" in shell or designs:
    shell["designs"] = designs
write(shell_path, shell)
if ours(launcher.get("variant")):
    if "variant" in note:
        launcher["variant"] = note["variant"]
    else:
        launcher.pop("variant")
    write(launcher_path, launcher)
os.remove(kept)
PY
}

command -v ryostore >/dev/null 2>&1 || { echo "ryostore is not here: this is not Ryoku. Use ./install.sh" >&2; exit 1; }
# RyoStore's checker needs git, and Ryoku on NixOS comes without it: borrowed
# from Nix for this run only, nothing is added to the system.
if ! command -v git >/dev/null 2>&1; then
    if [ -z "${SPARKFROST_GIT:-}" ] && command -v nix >/dev/null 2>&1; then
        echo "git is not here; Nix lends it for this run."
        SPARKFROST_GIT=1 exec nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#gitMinimal -c sh "$here/tools/ryoku-install.sh" "$@"
    fi
    echo "Ryoku's checker needs git: install it, then run this again." >&2
    exit 1
fi
if [ "${1:-}" = "--remove" ]; then
    if choices back; then
        ryoku-shell shells commit || true
    else
        # Not known what was there: Ryoku's own desktop.
        ryoku-shell shells apply orpheus || true
    fi
    # The bar that leaves gives the sound and game mode back first.
    [ -n "${SPARKFROST_NO_WAIT:-}" ] || sleep 5
    [ -f "$out/sparkfrost/item.toml" ] || python3 -I "$here/tools/pack-subshell.py" --out "$out"
    exec ryostore test --remove "$out/sparkfrost"
fi

python3 -I "$here/tools/pack-subshell.py" --out "$out"
case "${1:-}" in
--check) exec ryostore test --check "$out/sparkfrost" ;;
"" | --use) ryostore test "$out/sparkfrost" ;;
*) echo "Unknown option: $1" >&2; exit 2 ;;
esac
if [ "${1:-}" = "--use" ]; then
    choices keep
    ryoku-shell shells apply sparkfrost
fi

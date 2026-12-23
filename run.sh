#!/usr/bin/env bash
# SparkFrost on its own (outside Ryoku). Changes nothing in your current shell.
#
#   ./run.sh            run it, and keep it running: if Quickshell falls, it
#                       starts again; after three falls in a row it starts in
#                       safe mode (no endless effects); if that falls too, it
#                       stops and says where the log is
#   ./run.sh --solo     stop the other Quickshell instances first (your bar)
#   ./run.sh --safe     start in safe mode
#   ./run.sh --once     run it once, without the watch
#   ./run.sh --check    only say what is missing
#
# To stop it: Ctrl+C here, or  qs kill -p <this folder>

set -u
DIR="$(cd "$(dirname "$0")" && pwd)"

case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in ro*) RO=1 ;; *) RO= ;; esac
say() { if [ -n "$RO" ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi; }

SAFE= ONCE= SOLO= CHECK=
for a in "$@"; do
    case "$a" in
    --safe) SAFE=1 ;;
    --once) ONCE=1 ;;
    --solo) SOLO=1 ;;
    --check) CHECK=1 ;;
    *) say "Opțiune necunoscută: $a" "Unknown option: $a"; exit 2 ;;
    esac
done

required=()
optional=()
want() { command -v "$1" >/dev/null 2>&1 || optional+=("$1  ($(say "$2" "$3"))"); }

QS="$(command -v qs || command -v quickshell || true)"
[ -n "$QS" ] || required+=("$(say "qs  (pachetul quickshell)" "qs  (the quickshell package)")")
if [ -z "${WAYLAND_DISPLAY:-}" ]; then
    required+=("$(say "o sesiune Wayland  (SparkFrost nu merge pe X11)" "a Wayland session  (SparkFrost does not run on X11)")")
fi
# The bar is a layer-shell surface, and GNOME's compositor has no layer-shell.
case ":${XDG_CURRENT_DESKTOP:-}:" in
*:GNOME:*) required+=("$(say "alt compozitor decât GNOME  (GNOME nu are layer-shell; au Hyprland, niri, Sway, KDE Plasma, labwc, Wayfire, river)" "a compositor other than GNOME  (it has no layer-shell; Hyprland, niri, Sway, KDE Plasma, labwc, Wayfire and river have it)")") ;;
esac
# Debian, Ubuntu and openSUSE cut Qt's QML modules into packages of their own;
# without one of these the shell cannot load at all.
qml_dirs="${QML2_IMPORT_PATH:-}:${QML_IMPORT_PATH:-}:${NIXPKGS_QT6_QML_IMPORT_PATH:-}"
for q in qmake6 /usr/lib/qt6/bin/qmake6 /usr/lib/qt6/bin/qmake /usr/lib64/qt6/bin/qmake; do
    command -v "$q" >/dev/null 2>&1 && { qml_dirs="$qml_dirs:$("$q" -query QT_INSTALL_QML 2>/dev/null)"; break; }
done
for d in /usr/lib/qt6/qml /usr/lib64/qt6/qml /usr/lib/*/qt6/qml; do [ -d "$d" ] && qml_dirs="$qml_dirs:$d"; done
qml_has() {
    local IFS=: d
    for d in $qml_dirs; do [ -n "$d" ] && [ -f "$d/$1/qmldir" ] && return 0; done
    return 1
}
# Only where Qt's own modules are found: elsewhere (Nix, a build of your own)
# there is nothing to say.
if qml_has QtQuick; then
    for m in QtQuick/Shapes QtQuick/Effects QtQuick/Controls/Basic QtQuick/Window Qt/labs/folderlistmodel; do
        qml_has "$m" || required+=("$(say "modulul QML ${m//\//.}  (Debian/Ubuntu: un pachet qml6-module-…)" "the QML module ${m//\//.}  (Debian/Ubuntu: a qml6-module-… package)")")
    done
fi
want nmcli "networkmanager: panoul de rețea și DNS" "networkmanager: the network panel and DNS"
want sensors "lm_sensors: temperaturi" "lm_sensors: temperatures"
want cava "unda și praful de stele pe muzică" "the wave and the stardust on music"
want pactl "libpulse: egalizatorul" "libpulse: the equalizer"
want pw-cli "pipewire: egalizatorul" "pipewire: the equalizer"
want curl "vremea și testul de viteză" "the weather and the speed test"
want lsblk "util-linux: stocare" "util-linux: storage"
want notify-send "libnotify: avertismentele shell-ului" "libnotify: the shell's own warnings"
want matugen "accentul din wallpaper" "the accent from the wallpaper"
want hyprsunset "lumina caldă, pe Hyprland" "the warm light, on Hyprland"
want btop "butonul din panoul GPU" "the button in the GPU panel"
if command -v fc-list >/dev/null 2>&1; then
    fc-list | grep -qi "Noto Sans" || optional+=("$(say "fontul Noto Sans  (și Noto Sans CJK pentru japoneză)" "the Noto Sans font  (and Noto Sans CJK for Japanese)")")
fi

if [ ${#required[@]} -gt 0 ]; then
    say "Lipsesc (obligatoriu):" "Missing (required):"
    printf '  - %s\n' "${required[@]}"
fi
if [ ${#optional[@]} -gt 0 ]; then
    say "Lipsesc (opțional; funcțiile lor nu apar):" "Missing (optional; what they do will not show):"
    printf '  - %s\n' "${optional[@]}"
fi
[ ${#required[@]} -gt 0 ] && exit 1
[ -n "$CHECK" ] && { say "Gata de pornire." "Ready to start."; exit 0; }

if [ -n "$SOLO" ]; then
    say "Opresc celelalte instanțe Quickshell…" "Stopping the other Quickshell instances…"
    pkill -x quickshell 2>/dev/null
    pkill -x qs 2>/dev/null
    sleep 0.4
fi

[ -n "$SAFE" ] && export SPARKFROST_SAFE=1
[ -n "$ONCE" ] && exec "$QS" -p "$DIR"

# The watch. Quickshell starts itself again after a fall, in the same
# process, but not in its first ten seconds, and not at all when it was
# packaged without the crash handler. This covers those.
child=
trap 'trap - INT TERM HUP; [ -n "$child" ] && kill "$child" 2>/dev/null; wait 2>/dev/null; exit 0' INT TERM HUP
falls=0
while :; do
    began=$(date +%s)
    "$QS" -p "$DIR" &
    child=$!
    wait "$child"
    code=$?
    child=
    case $code in 0 | 130 | 143) exit 0 ;; esac
    now=$(date +%s)
    # A shell that ran for a minute starts the count afresh.
    [ $((now - began)) -ge 60 ] && falls=0
    falls=$((falls + 1))
    say "Quickshell s-a oprit (cod $code)." "Quickshell stopped (code $code)." >&2
    if [ "$falls" -ge 3 ]; then
        if [ -n "${SPARKFROST_SAFE:-}" ]; then
            say "Cade și în modul sigur; mă opresc. Jurnalul:  $QS log -p \"$DIR\"" "It falls in safe mode too; giving up. The log:  $QS log -p \"$DIR\"" >&2
            exit 1
        fi
        export SPARKFROST_SAFE=1
        falls=0
        say "Pornesc în modul sigur, fără efecte continue." "Starting in safe mode, without the endless effects." >&2
    fi
    sleep "${SPARKFROST_RETRY:-1}"
done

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
# Quickshell 0.3 brought the workspace and blur protocols; Fedora's 0.2.1 is
# late enough for all the rest.
if [ -n "$QS" ]; then
    v="$("$QS" --version 2>/dev/null | head -n1)"
    # openSUSE packs Noctalia's copy of Quickshell, with numbers of its own.
    case "$v" in *noctalia*) v=noctalia ;; *) v="$(printf %s "$v" | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -n1)" ;; esac
    case "$v" in
    0.0* | 0.1* | 0.2 | 0.2.0) required+=("$(say "Quickshell 0.3 sau mai nou  (ai $v)" "Quickshell 0.3 or newer  (you have $v)")") ;;
    0.2.*) optional+=("$(say "Quickshell 0.3  (ai $v: merge, dar fără blur, iar spațiile de lucru doar pe Hyprland, niri, Sway și KDE)" "Quickshell 0.3  (you have $v: it works, without the blur, and with workspaces only on Hyprland, niri, Sway and KDE)")") ;;
    esac
fi
# The bar is a layer-shell surface, and these desktops have no layer-shell.
case ":${XDG_CURRENT_DESKTOP:-}:" in
*:X-Cinnamon:* | *:Pantheon:* | *:Unity:*) required+=("$(say "alt compozitor decât cel din $XDG_CURRENT_DESKTOP  (nu are layer-shell; au Hyprland, niri, Sway, KDE Plasma, COSMIC, labwc, Wayfire)" "a compositor other than the one in $XDG_CURRENT_DESKTOP  (it has no layer-shell; Hyprland, niri, Sway, KDE Plasma, COSMIC, labwc and Wayfire have it)")") ;;
*:GNOME:*) required+=("$(say "alt compozitor decât GNOME  (GNOME nu are layer-shell; au Hyprland, niri, Sway, KDE Plasma, COSMIC, labwc, Wayfire)" "a compositor other than GNOME  (it has no layer-shell; Hyprland, niri, Sway, KDE Plasma, COSMIC, labwc and Wayfire have it)")") ;;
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
    # Debian's names: qml6-module- and the module's, in small letters.
    pkgs=
    for m in QtQuick/Shapes QtQuick/Effects QtQuick/Controls/Basic QtQuick/Window Qt/labs/folderlistmodel; do
        qml_has "$m" && continue
        n="$(printf %s "${m%/Basic}" | tr 'A-Z/' 'a-z-')"
        pkgs="$pkgs qml6-module-$n"
        required+=("$(say "modulul QML ${m//\//.}" "the QML module ${m//\//.}")")
    done
    if [ -n "$pkgs" ] && command -v apt >/dev/null 2>&1; then
        required+=("$(say "adică:  sudo apt install$pkgs" "that is:  sudo apt install$pkgs")")
    fi
fi
# Qt's plugins: how a window appears on Wayland at all, and the kinds of
# pictures it can open. Distributions cut these into packages too.
plug=
for d in ${qml_dirs//:/ }; do
    for p in "${d%/qml}/plugins"; do [ -z "$plug" ] && [ -d "$p/platforms" ] && plug="$p"; done
done
if [ -n "$plug" ]; then
    [ -e "$plug/wayland-shell-integration/libxdg-shell.so" ] || required+=("$(say "partea Wayland a lui Qt  (Debian/Ubuntu: qt6-wayland; Fedora: qt6-qtwayland; Arch: qt6-wayland)" "Qt's Wayland part  (Debian/Ubuntu: qt6-wayland; Fedora: qt6-qtwayland; Arch: qt6-wayland)")")
    [ -e "$plug/imageformats/libqsvg.so" ] || optional+=("$(say "iconițele SVG  (Debian/Ubuntu: qt6-svg-plugins; Fedora: qt6-qtsvg; Arch, Void: qt6-svg)" "SVG icons  (Debian/Ubuntu: qt6-svg-plugins; Fedora: qt6-qtsvg; Arch, Void: qt6-svg)")")
    [ -e "$plug/imageformats/libqwebp.so" ] || optional+=("$(say "poze WebP  (Debian/Ubuntu: qt6-image-formats-plugins; Fedora: qt6-qtimageformats; Arch, Void: qt6-imageformats)" "WebP pictures  (Debian/Ubuntu: qt6-image-formats-plugins; Fedora: qt6-qtimageformats; Arch, Void: qt6-imageformats)")")
fi
# NixOS wraps Quickshell with its Qt parts, by default without WebP.
q="$(command -v "${QS:-quickshell}" 2>/dev/null)"
q="$(readlink -f "${q:-/}" 2>/dev/null)"
case "$q" in
/nix/store/*) grep -aq qtimageformats "$q" 2>/dev/null || optional+=("$(say "poze WebP  (README, la NixOS)" "WebP pictures  (README, under NixOS)")") ;;
esac
want nmcli "networkmanager: comutatorul Wi-Fi și DNS" "networkmanager: the Wi-Fi switch and DNS"
want sensors "lm_sensors: temperaturi" "lm_sensors: temperatures"
want cava "unda și praful de stele pe muzică" "the wave and the stardust on music"
want pactl "libpulse: egalizatorul" "libpulse: the equalizer"
if command -v pactl >/dev/null 2>&1 && ! LC_ALL=C timeout 3 pactl info 2>/dev/null | grep -q "PipeWire"; then
    optional+=("$(say "pipewire-pulse  (egalizatorul și volumul pe programe; pactl nu găsește PipeWire)" "pipewire-pulse  (the equalizer and the volume of each program; pactl does not find PipeWire)")")
fi
want pw-cli "pipewire: egalizatorul" "pipewire: the equalizer"
want curl "vremea și testul de viteză" "the weather and the speed test"
want lsblk "util-linux: stocare" "util-linux: storage"
want notify-send "libnotify: avertismentele shell-ului" "libnotify: the shell's own warnings"
want matugen "accentul din wallpaper" "the accent from the wallpaper"
case ":${XDG_CURRENT_DESKTOP:-}:" in
*:Hyprland:*) want hyprsunset "lumina caldă" "the warm light" ;;
*:KDE:* | *:COSMIC:*) ;;
*) command -v gammastep >/dev/null 2>&1 || want wlsunset "sau gammastep: lumina caldă" "or gammastep: the warm light" ;;
esac
want btop "butonul din panoul GPU" "the button in the GPU panel"
if command -v fc-list >/dev/null 2>&1; then
    fc-list | grep -qi "Noto Sans" || optional+=("$(say "fontul Noto Sans  (și Noto Sans CJK pentru japoneză)" "the Noto Sans font  (and Noto Sans CJK for Japanese)")")
fi

# Everything in one line, with this distribution's names.
packages() {
    local id
    id=" $(. /etc/os-release 2>/dev/null; echo "${ID:-} ${ID_LIKE:-}") "
    case "$id" in
    *" arch "*) echo "sudo pacman -S --needed quickshell pipewire pipewire-pulse wireplumber cava lm_sensors networkmanager curl libnotify qt6-imageformats noto-fonts noto-fonts-cjk" ;;
    *" fedora "*) echo "sudo dnf install quickshell pipewire-pulseaudio wireplumber pipewire-utils pulseaudio-utils cava lm_sensors NetworkManager curl iproute libnotify qt6-qtimageformats google-noto-sans-fonts google-noto-sans-mono-fonts google-noto-sans-cjk-fonts" ;;
    *" void "*) echo "sudo xbps-install -S quickshell pipewire wireplumber cava lm_sensors NetworkManager curl iproute2 pulseaudio-utils libnotify qt6-imageformats qt6-svg noto-fonts-ttf noto-fonts-cjk" ;;
    *suse*) echo "sudo zypper install noctalia-qs pipewire-pulseaudio wireplumber pipewire-tools pulseaudio-utils cava sensors NetworkManager curl iproute2 util-linux libnotify-tools qt6-imageformats google-noto-sans-fonts google-noto-sans-mono-fonts google-noto-sans-jp-fonts" ;;
    *" debian "* | *" ubuntu "*) echo "sudo apt install quickshell qml6-module-qtquick-effects qml6-module-qt-labs-folderlistmodel qt6-image-formats-plugins pipewire-pulse wireplumber pipewire-bin pulseaudio-utils cava lm-sensors network-manager curl iproute2 libnotify-bin fonts-noto-core fonts-noto-mono fonts-noto-cjk" ;;
    esac
}

if [ ${#required[@]} -gt 0 ]; then
    say "Lipsesc (obligatoriu):" "Missing (required):"
    printf '  - %s\n' "${required[@]}"
fi
if [ ${#optional[@]} -gt 0 ]; then
    say "Lipsesc (opțional; funcțiile lor nu apar):" "Missing (optional; what they do will not show):"
    printf '  - %s\n' "${optional[@]}"
fi
if [ -n "$CHECK" ] && [ $((${#required[@]} + ${#optional[@]})) -gt 0 ]; then
    line="$(packages)"
    if [ -n "$line" ]; then
        say "Pachetele, dintr-o dată:" "The packages, in one go:"
        echo "  $line"
    fi
    if [ -z "$QS" ] && command -v apt-cache >/dev/null 2>&1 && ! apt-cache show quickshell >/dev/null 2>&1; then
        say "  (versiunea ta de sistem nu are încă Quickshell: vezi https://quickshell.org)" "  (your release does not have Quickshell yet: see https://quickshell.org)"
    fi
fi
[ ${#required[@]} -gt 0 ] && exit 1
[ -n "$CHECK" ] && { say "Gata de pornire." "Ready to start."; exit 0; }

if [ -n "$SOLO" ]; then
    say "Opresc celelalte instanțe Quickshell…" "Stopping the other Quickshell instances…"
    pkill -x quickshell 2>/dev/null
    pkill -x qs 2>/dev/null
    # Its name on NixOS.
    pkill -x '\.quickshell-wra' 2>/dev/null
    sleep 0.4
fi

[ -n "$SAFE" ] && export SPARKFROST_SAFE=1
[ -n "$ONCE" ] && exec "$QS" -p "$DIR"

# The watch. Quickshell starts itself again after a fall, in the same
# process, but not in its first ten seconds, and not at all when it was
# packaged without the crash handler. This covers those.
child=
# Asked to leave, Quickshell takes its helpers (nmcli monitor, cava) with it;
# killed, it would leave them behind.
leave() {
    trap - INT TERM HUP
    if [ -n "$child" ]; then
        timeout 2 "$QS" kill -p "$DIR" >/dev/null 2>&1
        for _ in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$child" 2>/dev/null || break; sleep 0.1; done
        kill "$child" 2>/dev/null
    fi
    wait 2>/dev/null
    exit 0
}
trap leave INT TERM HUP
falls=0
while :; do
    began=$(date +%s)
    "$QS" -p "$DIR" &
    child=$!
    wait "$child"
    code=$?
    child=
    case $code in 0 | 130 | 143) exit 0 ;; esac
    # The session ended (a log out): nothing to start again on.
    sleep 0.3
    case "$WAYLAND_DISPLAY" in /*) sock="$WAYLAND_DISPLAY" ;; *) sock="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/$WAYLAND_DISPLAY" ;; esac
    [ -S "$sock" ] || exit 0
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

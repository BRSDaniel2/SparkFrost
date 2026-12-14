#!/usr/bin/env bash
# SparkFrost – pornire de test. Nu modifică nimic din shell-ul tău actual.
#
#   ./run.sh            rulează SparkFrost lângă shell-ul tău (vei avea două bare)
#   ./run.sh --solo     oprește întâi celelalte instanțe Quickshell (bara ta
#                       actuală), apoi pornește SparkFrost
#   ./run.sh --check    doar verifică ce lipsește
#
# Înapoi la shell-ul vechi: Ctrl+C aici (sau `pkill -f "qs -p"`), apoi
# deconectează-te și reconectează-te, sau pornește-l cu comanda lui obișnuită.

set -u
DIR="$(cd "$(dirname "$0")" && pwd)"

required=()
optional=()
need() { command -v "$1" >/dev/null 2>&1 || required+=("$1  ($2)"); }
want() { command -v "$1" >/dev/null 2>&1 || optional+=("$1  ($2)"); }

need qs "pachetul quickshell / quickshell-git"
# Un compozitor cu layer-shell: Hyprland, niri sau Sway au și spațiile de lucru.
if [ -z "${HYPRLAND_INSTANCE_SIGNATURE:-}${NIRI_SOCKET:-}${SWAYSOCK:-}${I3SOCK:-}" ]; then
    optional+=("Hyprland, niri sau Sway  (pe alt compozitor bara merge, dar fără spații de lucru dacă nu are ext-workspace)")
fi
want nmcli "networkmanager: panoul de rețea și DNS"
want sensors "lm_sensors: temperaturi"
want cava "cava: unda și praful de stele pe muzică"
want pactl "libpulse: egalizatorul"
want pw-cli "pipewire: egalizatorul"
want curl "curl: vremea și testul de viteză"
want lsblk "util-linux: stocare"
want matugen "matugen: accentul din wallpaper"
want hyprsunset "hyprsunset: lumina caldă"
want btop "btop: butonul din panoul GPU"
fc-list 2>/dev/null | grep -qi "IBM Plex Sans" || optional+=("ttf-ibm-plex  (fontul interfeței, inclusiv IBM Plex Sans JP)")

if [ ${#required[@]} -gt 0 ]; then
    echo "Lipsesc (obligatoriu):"
    printf '  - %s\n' "${required[@]}"
fi
if [ ${#optional[@]} -gt 0 ]; then
    echo "Lipsesc (opțional, unele funcții nu vor apărea):"
    printf '  - %s\n' "${optional[@]}"
fi
[ ${#required[@]} -gt 0 ] && exit 1

case "${1:-}" in
--check)
    echo "Gata de pornire."
    exit 0
    ;;
--solo)
    echo "Opresc celelalte instanțe Quickshell…"
    pkill -x quickshell 2>/dev/null
    pkill -f "^qs( |$)" 2>/dev/null
    sleep 0.4
    ;;
esac

echo "Pornesc SparkFrost din $DIR"
echo "Setările se salvează în ${XDG_CONFIG_HOME:-$HOME/.config}/sparkfrost/settings.json"
exec qs -p "$DIR"

#!/usr/bin/env bash
# SparkFrost – adună informațiile de care am nevoie ca să potrivesc shell-ul cu
# sistemul tău (și ca să-l pregătesc pentru magazinul Ryoku).
# Nu citește parole, tokenuri sau fișiere personale; afișează doar versiuni,
# căi și numele fișierelor de configurare. Verifică textul înainte să-l trimiți.

section() { printf '\n## %s\n' "$1"; }

section "Sistem"
grep -E '^(NAME|PRETTY_NAME|ID|ID_LIKE|VERSION_ID|BUILD_ID|VARIANT)=' /etc/os-release 2>/dev/null
uname -r

section "Versiuni"
qs --version 2>/dev/null | head -n1 || echo "quickshell: lipsă"
hyprctl version 2>/dev/null | head -n2
pacman -Q quickshell quickshell-git hyprland cava lm_sensors matugen hyprsunset ttf-ibm-plex pipewire networkmanager 2>/dev/null

section "Configurația Hyprland (doar numele fișierelor)"
ls -1 "${XDG_CONFIG_HOME:-$HOME/.config}/hypr" 2>/dev/null
hyprctl eval "return 1" >/dev/null 2>&1 && echo "config Lua: da" || echo "config Lua: nu (hyprlang)"

section "Cum pornește shell-ul actual"
ps -eo args= 2>/dev/null | grep -E '(^| )(qs|quickshell|ags|waybar|eww)( |$)' | grep -v grep | sed "s|$HOME|~|g"
ls -1 "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell" 2>/dev/null | sed 's/^/quickshell\//'

section "Ryoku (fișiere și căi)"
for d in /usr/share/ryoku /etc/ryoku /opt/ryoku "${XDG_CONFIG_HOME:-$HOME/.config}/ryoku" "${XDG_DATA_HOME:-$HOME/.local/share}/ryoku"; do
    [ -e "$d" ] && { echo "$d:"; find "$d" -maxdepth 2 \( -name '*.json' -o -name '*.toml' -o -name '*.yaml' -o -name '*.yml' -o -name '*.conf' -o -type d \) 2>/dev/null | sed "s|$HOME|~|g" | head -n 60; }
done
command -v ryoku >/dev/null 2>&1 && { echo "comanda ryoku:"; ryoku --help 2>&1 | head -n 40; }

section "Wallpaper"
command -v swww >/dev/null && swww query 2>/dev/null | sed "s|$HOME|~|g" | head -n3
hyprctl hyprpaper listactive 2>/dev/null | sed "s|$HOME|~|g" | head -n3

section "Ecrane"
hyprctl monitors 2>/dev/null | grep -E '^Monitor|[0-9]+x[0-9]+@|scale:' | head -n 12

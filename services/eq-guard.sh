#!/bin/sh
# Gives the sound back when the equalizer goes away with the shell: Ryoku
# ends its shell to change desktops, and a shell that is ended says no goodbye.
# PipeWire would then still hold the equalizer as your output, and play on
# whichever other one it likes best.
#
#   eq-guard.sh <settings.json>
#
# One of these waits, outside the shell, for as long as the filter runs. It
# does nothing if the filter is back within a few seconds (a restart), or if
# you have picked an output of your own.
# Ryoku ends everything its shell has started, so where there is systemd it
# waits as a small service of your account ("start" asks for that).
if [ "$1" = start ]; then
    if command -v systemd-run >/dev/null 2>&1; then
        systemctl --user is-active --quiet sparkfrost-eq-guard.service 2>/dev/null && exit 0
        systemd-run --user --quiet --collect --unit=sparkfrost-eq-guard --description="SparkFrost: gives the sound back" sh "$0" "$2" 2>/dev/null && exit 0
    fi
    exec sh "$0" "$2"
fi
f="${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.conf"
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.guard" || exit 1
command -v flock >/dev/null 2>&1 && { flock -n 9 || exit 0; }
filter() { pgrep -u "$(id -u)" -f "^pipewire -c $f\$" | head -n 1; }
while :; do
    p=$(filter)
    if [ -n "$p" ]; then
        tail --pid="$p" -s 3 -f /dev/null 2>/dev/null || while kill -0 "$p" 2>/dev/null; do sleep 5; done
    fi
    sleep "${SPARKFROST_GUARD:-9}"
    [ -n "$(filter)" ] || break
done
case "$(pw-metadata -n default 0 default.configured.audio.sink 2>/dev/null)" in
*effect_input.sparkfrost*) ;;
# An output you have chosen since. (Nothing at all: let go of with the filter.)
*'"name"'*) exit 0 ;;
esac
old=$(sed -nE 's/.*"eqRestoreSink": *"([^"]+)".*/\1/p' "$1" 2>/dev/null | head -n 1)
[ -n "$old" ] && pactl set-default-sink "$old"

#!/bin/sh
# The checks for the Sound → Playback (Redare) progress bar, on the computer
# that runs SparkFrost: screenshots (grim + slurp), cava's lifecycle (pgrep),
# CPU (top), which monitor cava listens to and the proof, the bar's frame
# times, and the files this work changed. It asks you to do each step in the
# shell and press Enter; it never restarts the shell itself.
#
#   tools/sunet-verify.sh [output folder]      (default ~/sparkfrost-sunet-check)
#
# For the frame times the shell must run with SPARKFROST_DEBUG_SUNET=1 in its
# environment (the bar then logs its bands ten times a second and its frame
# times every ten seconds). Without it the other checks still run.

out=${1:-$HOME/sparkfrost-sunet-check}
repo=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$out" || exit 1
report=$out/report.txt
: > "$report"

say() { printf '%s\n' "$*" | tee -a "$report"; }
run() { say "\$ $*"; sh -c "$*" 2>&1 | tee -a "$report"; say ""; }
ask() { printf '\n>>> %s\n    Press Enter when ready. ' "$*"; read -r _; printf '\n' >> "$report"; say "## $*"; }
need() { command -v "$1" >/dev/null 2>&1 || say "(missing: $1)"; }

for c in cava grim slurp top pgrep pactl pw-link git; do need "$c"; done

say "# SparkFrost Redare bar checks, $(date)"
run "cava -v"

# The running shell: its config path and whether the debug log is on.
qspid=$(pgrep -x quickshell | head -1)
[ -n "$qspid" ] || qspid=$(pgrep -x qs | head -1)
qspath=""
debug=no
if [ -n "$qspid" ]; then
    qspath=$(tr '\0' '\n' < /proc/"$qspid"/cmdline | sed -n '/^-p$/{n;p;q}; /^--path$/{n;p;q}')
    tr '\0' '\n' < /proc/"$qspid"/environ 2>/dev/null | grep -q '^SPARKFROST_DEBUG_SUNET=[^0]' && debug=yes
fi
say "shell pid: ${qspid:-not found}; path: ${qspath:-?}; SPARKFROST_DEBUG_SUNET: $debug"
if [ "$debug" = no ]; then
    say "For the frame times, start the shell once with the variable, then run this again:"
    say "  alone:  SPARKFROST_DEBUG_SUNET=1 ./run.sh"
    say "  Ryoku:  qs kill -p ~/.config/quickshell/shell; SPARKFROST_DEBUG_SUNET=1 qs -p ~/.config/quickshell/shell -d"
fi

# The shell's log, for the bar's lines (qs log reads a running instance's log).
shell_log() {
    [ -n "$qspath" ] || return 1
    qs log -p "$qspath" 2>/dev/null || quickshell log -p "$qspath" 2>/dev/null
}
# The last 5 s of the bar's bands (ten lines a second) into a file.
bands() {
    [ "$debug" = yes ] || return 0
    shell_log | grep 'sunet bass' | tail -50 > "$out/bands-$1.txt"
    say "bands, last 5 s: $out/bands-$1.txt ($(wc -l < "$out/bands-$1.txt") lines)"
    head -3 "$out/bands-$1.txt" | tee -a "$report"
}

conf=${XDG_CONFIG_HOME:-$HOME/.config}/sparkfrost/cava-sunet.conf

geom=""
shot() {
    if [ -z "$geom" ]; then
        printf '    Select the progress bar (with its times) once; the same area is used for every shot.\n'
        geom=$(slurp) || return 1
        say "area: $geom"
    fi
    grim -g "$geom" "$out/$1.png" && say "screenshot: $out/$1.png"
}

ask "1/6 Open Sound → Playback (Redare) and play a BASS-HEAVY track, on the device you normally use."
sleep 2
run "pgrep -a cava"
run "grep '^source' '$conf'"
say "The player's stream and the device it plays on, and the monitor cava is linked to:"
run "pactl list short sink-inputs"
run "pactl list short sinks"
run "pw-link -l | grep -A1 'monitor_F' | grep -v '^--'"
run "top -b -n 3 -d 1 | grep -E 'quickshell|qs|cava'"
shot 1-bass
sleep 5
bands bass

ask "2/6 Now play a QUIET PIANO track (e.g. Einaudi, Nuvole bianche), still on Sound → Playback."
sleep 6
shot 2-piano
bands piano
run "grep '^source' '$conf'"

ask "3/6 PAUSE the player (leave the panel open)."
sleep 2
run "pgrep -a cava || echo '(no cava: as it should be)'"
shot 3-paused

ask "4/6 Play again, then press and hold on the bar and drag slowly; the shot is taken 3 s after Enter."
sleep 3
shot 4-drag

ask "5/6 Let go, then CLOSE the sound panel."
sleep 2
run "pgrep -a cava || echo '(no cava: as it should be)'"
run "top -b -n 3 -d 1 | grep -E 'quickshell|qs|cava'"

say "## 6/6 The bar's own log lines and the files changed"
if [ "$debug" = yes ]; then
    log=$(shell_log)
    if [ -n "$log" ]; then
        printf '%s\n' "$log" | grep -E 'SparkFrost Redare' | tail -5 | tee -a "$report"
        printf '%s\n' "$log" | grep -E 'sunet frames' | tail -6 | tee -a "$report"
    else
        say "(could not read the shell's log with 'qs log'; copy the lines starting with 'sunet' from where the shell prints)"
    fi
fi
run "git -C '$repo' log --oneline -3"
run "git -C '$repo' diff --stat 58633cf HEAD"
run "git -C '$repo' status --short"

say "Done. Everything is in $out (report.txt and the screenshots)."

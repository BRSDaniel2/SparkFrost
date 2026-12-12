#!/bin/sh
# How much SparkFrost costs with and without game mode, on the computer that
# runs it: the shell's CPU, Hyprland's CPU and the GPU (NVIDIA through
# nvidia-smi) over 20 s with game mode off, 20 s on, 20 s off again. Game mode
# is switched through the shell's IPC, nothing else is changed. Also: the
# PipeWire version and whether the equalizer runs its two crossing chains.
#
#   tools/game-verify.sh [output folder]      (default ~/sparkfrost-game-check)
#
# Leave the desktop alone while it measures (music may play: that is the
# case game mode helps most).

out=${1:-$HOME/sparkfrost-game-check}
mkdir -p "$out" || exit 1
report=$out/report.txt
: > "$report"
secs=20

say() { printf '%s\n' "$*" | tee -a "$report"; }
need() { command -v "$1" >/dev/null 2>&1 || say "(missing: $1)"; }
for c in qs pgrep awk pw-dump pipewire; do need "$c"; done

say "# SparkFrost game mode check, $(date)"

# The running shell (Ryoku's is `qs -c shell`; on its own, `qs -p <path>`),
# and how to reach it for the IPC call.
qspid=$(pgrep -fx 'qs -c shell' | head -1)
[ -n "$qspid" ] || qspid=$(pgrep -fx 'quickshell -c shell' | head -1)
[ -n "$qspid" ] || qspid=$(pgrep -f 'qs -p .*sparkfrost' | head -1)
[ -n "$qspid" ] || qspid=$(pgrep -x quickshell | head -1)
[ -n "$qspid" ] || qspid=$(pgrep -x qs | head -1)
[ -n "$qspid" ] || { say "SparkFrost (quickshell) is not running."; exit 1; }
cmdline=$(tr '\0' '\n' < /proc/"$qspid"/cmdline)
qspath=$(printf '%s\n' "$cmdline" | sed -n '/^-p$/{n;p;q}; /^--path$/{n;p;q}')
qsconf=$(printf '%s\n' "$cmdline" | sed -n '/^-c$/{n;p;q}; /^--config$/{n;p;q}')
hypid=$(pgrep -x Hyprland | head -1)
say "shell pid $qspid (path: ${qspath:-none}, config: ${qsconf:-none}), Hyprland pid ${hypid:-?}"
ipc() {
    if [ -n "$qspath" ]; then
        qs -p "$qspath" ipc call sparkfrost "$@"
    elif [ -n "$qsconf" ]; then
        qs -c "$qsconf" ipc call sparkfrost "$@"
    else
        qs ipc call sparkfrost "$@"
    fi
}

ticks() { awk '{print $14 + $15}' /proc/"$1"/stat 2>/dev/null || echo 0; }
hz=$(getconf CLK_TCK)

# One measurement: CPU of the shell and of Hyprland (% of one core), the GPU's
# load, clock and power, averaged over $secs seconds.
measure() {
    label=$1
    s0=$(ticks "$qspid"); h0=$(ticks "${hypid:-0}")
    gpu=""
    if command -v nvidia-smi >/dev/null 2>&1; then
        gpu=$(nvidia-smi --query-gpu=utilization.gpu,clocks.gr,power.draw --format=csv,noheader,nounits -l 1 2>/dev/null &
              p=$!; sleep "$secs"; kill "$p" 2>/dev/null)
    else
        sleep "$secs"
    fi
    s1=$(ticks "$qspid"); h1=$(ticks "${hypid:-0}")
    shell=$(awk -v a="$s0" -v b="$s1" -v hz="$hz" -v t="$secs" 'BEGIN { printf "%.2f", (b - a) / hz / t * 100 }')
    hypr=$(awk -v a="$h0" -v b="$h1" -v hz="$hz" -v t="$secs" 'BEGIN { printf "%.2f", (b - a) / hz / t * 100 }')
    g=$(printf '%s\n' "$gpu" | awk -F', *' 'NF >= 3 { u += $1; c += $2; w += $3; n++ } END { if (n) printf "GPU %.0f%% · %.0f MHz · %.1f W", u / n, c / n, w / n; else print "GPU: no reading" }')
    say "$(printf '%-12s shell %6s%%  Hyprland %6s%%  %s' "$label" "$shell" "$hypr" "$g")"
}

# As it was before, put back at the end (during a game, "on" means automatic).
was=$(ipc gameState 2>/dev/null | tr -d '"[:space:]')
say "game mode at the start: ${was:-unknown}"

say ""
say "## ${secs} s each, CPU as % of one core"
ipc game off >/dev/null 2>&1
sleep 3
measure "normal"
ipc game on >/dev/null 2>&1
sleep 3
measure "game mode"
ipc game off >/dev/null 2>&1
sleep 3
measure "normal again"
if [ "$was" = "on" ]; then
    ipc game on >/dev/null 2>&1
    say "game mode put back on"
fi

say ""
say "## Equalizer"
say "$(pipewire --version 2>/dev/null | tail -1)"
if pw-dump 2>/dev/null | grep -q '"effect_input.sparkfrost_eq"'; then
    conf="${XDG_RUNTIME_DIR:-/tmp}/sparkfrost-eq.conf"
    if grep -q 'a_level' "$conf" 2>/dev/null && grep -q 'b_level' "$conf" 2>/dev/null; then
        say "on, two crossing chains (click-free changes)"
    else
        say "on, plain chain (this PipeWire could not load the crossing graph)"
    fi
else
    say "off (turn it on in Sound → Equalizer to check it)"
fi

say ""
say "Report: $report"

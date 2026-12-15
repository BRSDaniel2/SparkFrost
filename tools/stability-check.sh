#!/bin/sh
# Is SparkFrost steady on this computer? One report, nothing changed:
#   - Quickshell, Qt, PipeWire and Hyprland versions, and whether Quickshell
#     still matches Qt;
#   - every Quickshell crash since a date: systemd's core dumps and
#     Quickshell's own reports (when, the signal, the first named frames);
#   - the warnings and errors of each running shell, counted;
#   - the shell's CPU and memory over a minute (half of it still, half with
#     music if something plays).
#
#   tools/stability-check.sh [since] [output folder]
#       since   default 2026-12-13 (the PipeWire crashes)
#       folder  default ~/sparkfrost-stability-check
#
# Home paths are written as ~. Read the report before you send it on.

since=${1:-2026-12-13}
out=${2:-$HOME/sparkfrost-stability-check}
mkdir -p "$out" || exit 1
report=$out/report.txt
: > "$report"

say() { printf '%s\n' "$*" | sed "s|$HOME|~|g" | tee -a "$report"; }
run() { say "\$ $*"; sh -c "$*" 2>&1 | sed "s|$HOME|~|g" | tee -a "$report"; say ""; }
section() { say ""; say "## $*"; }

say "# SparkFrost stability check, $(date '+%Y-%m-%d %H:%M'), since $since"

section "Versions"
run "qs --version"
command -v pacman >/dev/null && run "pacman -Q quickshell qt6-base pipewire hyprland 2>/dev/null"
run "qs --private-check-compat 2>&1 | sed 's/\x1b\[[0-9;]*m//g' || true"

section "Core dumps (systemd)"
if command -v coredumpctl >/dev/null; then
    run "coredumpctl list --no-pager --since '$since' 2>/dev/null | grep -i -E 'quickshell|/qs( |$)|^ *TIME' || echo 'none'"
else
    say "(coredumpctl missing)"
fi

section "Quickshell's crash reports"
dir="${XDG_CACHE_HOME:-$HOME/.cache}/quickshell/crashes"
n=0
if [ -d "$dir" ]; then
    for f in $(find "$dir" -name report.txt -newermt "$since" 2>/dev/null | sort); do
        n=$((n + 1))
        say "- $(date -d "@$(stat -c %Y "$f")" '+%Y-%m-%d %H:%M') · $(sed -n 's/^Signal: //p' "$f" | head -n 1)"
        sed -n '/===== Stacktrace =====/,/===== Log Tail =====/p' "$f" | grep -E '^#' | head -n 8 | sed "s|$HOME|~|g; s/^/    /" | tee -a "$report"
    done
fi
say "$n since $since"

section "Warnings and errors of the running shells (counted)"
for id in $(qs list --all 2>/dev/null | sed -n 's/^Instance \([^:]*\):.*/\1/p'); do
    say "instance $id ($(qs list --all 2>/dev/null | sed -n "/^Instance $id:/,/^Instance /s/^  Config path: //p" | head -n 1 | sed "s|$HOME|~|g"))"
    qs log -i "$id" --tail 4000 2>/dev/null | sed 's/\x1b\[[0-9;]*m//g' | grep -E ' (WARN|ERROR|CRIT|FATAL)|TypeError|ReferenceError|Cannot read' | sed -E 's/^.*(WARN|ERROR|CRIT|FATAL)[^:]*: //' | sed "s|$HOME|~|g" | sort | uniq -c | sort -rn | head -n 25 | tee -a "$report"
done

section "CPU and memory of the shell"
pids=$(pgrep -x quickshell; pgrep -x qs)
ticks=$(getconf CLK_TCK 2>/dev/null || echo 100)
cpu() { awk '{print $14 + $15}' "/proc/$1/stat" 2>/dev/null; }
measure() { # label seconds
    for p in $pids; do eval "a_$p=\$(cpu $p)"; done
    t0=$(date +%s.%N)
    sleep "$2"
    t1=$(date +%s.%N)
    for p in $pids; do
        eval "a=\$a_$p"; b=$(cpu "$p")
        [ -n "$a" ] && [ -n "$b" ] || continue
        pct=$(awk -v a="$a" -v b="$b" -v t0="$t0" -v t1="$t1" -v hz="$ticks" 'BEGIN { printf "%.2f", (b - a) / hz / (t1 - t0) * 100 }')
        pss=$(awk '/^Pss:/{print int($2/1024)}' "/proc/$p/smaps_rollup" 2>/dev/null)
        say "$1: pid $p, ${pct}% of one core, PSS ${pss:-?} MB"
    done
}
if [ -z "$pids" ]; then
    say "(no running Quickshell)"
else
    playing=$(command -v playerctl >/dev/null && playerctl -a status 2>/dev/null | grep -c Playing)
    say "players playing now: ${playing:-unknown}"
    measure "30 s as it is" 30
    say "(For the idle figure: leave the computer alone and nothing playing; after a minute the bar rests.)"
    measure "next 30 s" 30
fi

say ""
say "Report: $report"

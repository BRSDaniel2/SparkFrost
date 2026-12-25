#!/usr/bin/env bash
# Install SparkFrost for your account, on any distribution, and take it out
# again without a trace. Never asks for root, never edits a file it did not
# make (except one marked line, and only with --autostart).
#
#   ./install.sh               install, or update; starts it now and at login
#   ./install.sh --replace     and put aside the bar and notification programs
#                              that run as services of your account
#   ./install.sh --autostart   and, where the session has no services (Sway,
#                              labwc, Hyprland without uwsm), add the one line
#                              that starts it to the compositor's own file
#   ./install.sh --check       only say what is missing and what would be done
#   ./install.sh --remove      take it out; what was put aside comes back
#   ./install.sh --remove --purge    and delete your SparkFrost settings too
#
# Inside Ryoku it hands over to tools/ryoku-install.sh.
set -u
DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/sparkfrost"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost"
NOTE="$STATE/install.txt"
UNIT="$CONFIG/systemd/user/sparkfrost.service"
CMD="$HOME/.local/bin/sparkfrost"
MARK="made by SparkFrost install.sh"

case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in ro*) RO=1 ;; *) RO= ;; esac
say() { if [ -n "$RO" ]; then printf '%s\n' "$1"; else printf '%s\n' "$2"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }

REPLACE= AUTO= CHECK= REMOVE= PURGE=
for a in "$@"; do
    case "$a" in
    --replace) REPLACE=1 ;;
    --autostart) AUTO=1 ;;
    --check) CHECK=1 ;;
    --remove) REMOVE=1 ;;
    --purge) PURGE=1 ;;
    *) say "Opțiune necunoscută: $a" "Unknown option: $a"; exit 2 ;;
    esac
done
[ -n "$PURGE" ] && [ -z "$REMOVE" ] && { say "--purge merge numai cu --remove." "--purge goes only with --remove."; exit 2; }
[ "$(id -u)" = 0 ] && [ -z "${SPARKFROST_ROOT_OK:-}" ] && { say "Fără sudo: se instalează pentru contul tău." "Without sudo: it installs for your own account."; exit 2; }

purge() {
    [ -n "$PURGE" ] || { say "Setările tale au rămas în $CONFIG/sparkfrost (le șterge --remove --purge)." "Your settings are still in $CONFIG/sparkfrost (--remove --purge deletes them)."; return; }
    rm -rf -- "${CONFIG:?}/sparkfrost" "${STATE:?}" "${CACHE:?}"
    say "Am șters și setările SparkFrost." "The SparkFrost settings are deleted too."
}

# ── Inside Ryoku

if have ryostore && have ryoku-shell && [ -z "${SPARKFROST_ALONE:-}" ]; then
    if [ -n "$REMOVE" ]; then
        "$DIR/tools/ryoku-install.sh" --remove || exit $?
        purge
        exit 0
    fi
    [ -n "$CHECK" ] && exec "$DIR/tools/ryoku-install.sh" --check
    exec "$DIR/tools/ryoku-install.sh" --use
fi

# ── On its own

services() { have systemctl && systemctl --user is-active --quiet graphical-session.target 2>/dev/null; }
note() { mkdir -p "$STATE"; grep -qxF -- "$1" "$NOTE" 2>/dev/null || printf '%s\n' "$1" >>"$NOTE"; }
ours() { [ ! -e "$1" ] || grep -qF -- "$MARK" "$1"; }

# The file and the line that start a program at login, for this compositor.
home_of() {
    FILE= LINE=
    case ":${XDG_CURRENT_DESKTOP:-}:" in
    *:Hyprland:*)
        # Its newer Lua file has its own way to start things: left to you.
        if [ -f "$CONFIG/hypr/hyprland.conf" ] && [ ! -f "$CONFIG/hypr/hyprland.lua" ]; then
            FILE="$CONFIG/hypr/hyprland.conf" LINE="exec-once = \"$DIR/run.sh\""
        fi ;;
    *:sway:* | *:Sway:*) FILE="$CONFIG/sway/config" LINE="exec \"$DIR/run.sh\"" ;;
    *:labwc:* | *:labwc:wlroots:*) FILE="$CONFIG/labwc/autostart" LINE="\"$DIR/run.sh\" &" ;;
    esac
}

stop_it() {
    # Its own service first, or it would be started again.
    have systemctl && [ -f "$UNIT" ] && systemctl --user stop sparkfrost.service 2>/dev/null
    pkill -u "$(id -u)" -f "^(bash|/usr/bin/env bash|/bin/bash|/usr/bin/bash) $DIR/run\.sh" 2>/dev/null
    for q in qs quickshell; do have "$q" && { "$q" kill -p "$DIR" >/dev/null 2>&1; break; }; done
    # The equalizer's filter, and the output it played into.
    have systemctl && systemctl --user stop sparkfrost-eq-guard.service 2>/dev/null
    if have pactl && [ "$(pactl get-default-sink 2>/dev/null)" = "effect_input.sparkfrost_eq" ]; then
        old=$(sed -nE 's/.*"eqRestoreSink": *"([^"]*)".*/\1/p' "$CONFIG/sparkfrost/settings.json" 2>/dev/null | head -n1)
        [ -n "$old" ] && pactl set-default-sink "$old" 2>/dev/null
    fi
    pkill -u "$(id -u)" -f "^pipewire -c .*/sparkfrost-eq\.conf$" 2>/dev/null
    return 0
}

if [ -n "$REMOVE" ]; then
    stop_it
    if [ -f "$NOTE" ]; then
        while read -r kind what; do
            case "$kind" in
            file)
                [ "$what" = "$UNIT" ] && systemctl --user disable sparkfrost.service >/dev/null 2>&1
                [ -e "$what" ] && ours "$what" && rm -f -- "$what" ;;
            line)
                # Only our own marked line leaves; the rest stays as it is.
                if [ -f "$what" ] && grep -qF -- "# $MARK" "$what"; then
                    tmp=$(mktemp) && { grep -vF -- "# $MARK" "$what" || true; } >"$tmp" && cat "$tmp" >"$what"
                    rm -f -- "$tmp"
                fi ;;
            open) [ -s "$what" ] && [ -z "$(tail -c1 "$what")" ] && tmp=$(mktemp) && head -c -1 "$what" >"$tmp" && cat "$tmp" >"$what" && rm -f -- "$tmp" ;;
            unit) systemctl --user enable --now "$what" >/dev/null 2>&1 && say "Repornit: $what" "Started again: $what" ;;
            esac
        done < <(grep -v "^open " "$NOTE"; grep "^open " "$NOTE")
        rm -f -- "$NOTE"
        have systemctl && systemctl --user daemon-reload 2>/dev/null
    fi
    # The blur rules and a game mode left on live only in Hyprland's memory.
    [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && have hyprctl && hyprctl reload >/dev/null 2>&1
    say "SparkFrost e scos. Dosarul $DIR a rămas; îl poți șterge." "SparkFrost is out. The folder $DIR is still here; you can delete it."
    purge
    exit 0
fi

"$DIR/run.sh" --check || exit 1

# Programs that do the same work. Two can live together, but look odd.
others=()
for p in waybar ironbar eww ags gjs-bar hyprpanel sfwbar yambar mako dunst swaync fnott; do
    pgrep -u "$(id -u)" -x "$p" >/dev/null 2>&1 && others+=("$p")
done
aside=()
if have systemctl; then
    for p in "${others[@]}"; do
        systemctl --user is-active --quiet "$p.service" 2>/dev/null && aside+=("$p.service")
    done
fi
home_of
way=self
services && way=service
[ "$way" = self ] && [ -n "$AUTO" ] && [ -n "$FILE" ] && way=line

if [ -n "$CHECK" ]; then
    case $way in
    service) say "Ar porni ca serviciu al contului: $UNIT" "It would start as a service of your account: $UNIT" ;;
    *) say "Sesiunea nu are servicii: ar porni acum, iar la login printr-o linie în fișierul compozitorului." "The session has no services: it would start now, and at login through a line in the compositor's file." ;;
    esac
    [ ${#others[@]} -gt 0 ] && say "Rulează și: ${others[*]}" "Also running: ${others[*]}"
    exit 0
fi

ours "$CMD" || { say "$CMD există și nu e al nostru; nu îl ating." "$CMD exists and is not ours; it is left alone."; CMD=; }
if [ -n "$CMD" ]; then
    mkdir -p "$(dirname "$CMD")"
    cat >"$CMD" <<EOF
#!/bin/sh
# $MARK
# sparkfrost launcher | windows | power | guide | settings | toggle cc | sound mix | game toggle
q=\$(command -v qs || command -v quickshell) || exit 1
[ \$# -gt 0 ] || set -- settings
exec "\$q" -p "$DIR" ipc call sparkfrost "\$@"
EOF
    chmod +x "$CMD"
    note "file $CMD"
fi

if [ -n "$REPLACE" ]; then
    for u in "${aside[@]}"; do
        was=$(systemctl --user is-enabled "$u" 2>/dev/null)
        systemctl --user disable --now "$u" >/dev/null 2>&1 || systemctl --user stop "$u" 2>/dev/null
        [ "$was" = enabled ] && note "unit $u"
        say "Pus deoparte: $u" "Put aside: $u"
    done
fi

# "Started" is said only once the shell answers.
answers() {
    local q i
    q=$(command -v qs || command -v quickshell)
    for i in $(seq 40); do
        "$q" -p "$DIR" ipc show 2>/dev/null | grep -q "target sparkfrost" && return 0
        sleep 0.5
    done
    say "SparkFrost nu răspunde după 20 de secunde. Vezi de ce:  $DIR/run.sh --once" "SparkFrost does not answer after 20 seconds. See why:  $DIR/run.sh --once"
    say "Înapoi ca înainte:  $DIR/install.sh --remove" "Back as it was:  $DIR/install.sh --remove"
    exit 1
}

stop_it
if [ $way = service ]; then
    ours "$UNIT" || { say "$UNIT există și nu e al nostru." "$UNIT exists and is not ours."; exit 1; }
    mkdir -p "$(dirname "$UNIT")"
    # A % would be read by systemd as the start of a code.
    cat >"$UNIT" <<EOF
# $MARK
[Unit]
Description=SparkFrost desktop shell
PartOf=graphical-session.target
After=graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY

[Service]
ExecStart="${DIR//%/%%}/run.sh"
# The programs you open from the launcher outlive it.
KillMode=process

[Install]
WantedBy=graphical-session.target
EOF
    note "file $UNIT"
    systemctl --user daemon-reload && systemctl --user enable sparkfrost.service >/dev/null 2>&1 && systemctl --user restart sparkfrost.service || { say "Serviciul nu a pornit:  systemctl --user status sparkfrost" "The service did not start:  systemctl --user status sparkfrost"; exit 1; }
    answers
    say "SparkFrost rulează și pornește la fiecare login." "SparkFrost is running and starts at every login."
else
    if [ $way = line ]; then
        mkdir -p "$(dirname "$FILE")"
        if ! grep -qF -- "# $MARK" "$FILE" 2>/dev/null; then
            # A file that does not end its last line would swallow ours.
            [ -s "$FILE" ] && [ -n "$(tail -c1 "$FILE")" ] && echo >>"$FILE" && note "open $FILE"
            printf '%s # %s\n' "$LINE" "$MARK" >>"$FILE"
        fi
        note "line $FILE"
        say "Pornește la login din $FILE." "It starts at login from $FILE."
    elif [ -n "$FILE" ]; then
        say "Ca să pornească la login, adaugă în $FILE  (sau rulează cu --autostart):" "To start it at login, add to $FILE  (or run this with --autostart):"
        echo "  $LINE"
    else
        say "Ca să pornească la login, pune în pornirea compozitorului comanda:" "To start it at login, have the compositor start:"
        echo "  $DIR/run.sh"
    fi
    if have setsid; then setsid "$DIR/run.sh" >/dev/null 2>&1 </dev/null & else nohup "$DIR/run.sh" >/dev/null 2>&1 </dev/null & fi
    answers
    say "SparkFrost a pornit." "SparkFrost has started."
fi
left=()
for p in "${others[@]}"; do pgrep -u "$(id -u)" -x "$p" >/dev/null 2>&1 && left+=("$p"); done
[ ${#left[@]} -gt 0 ] && say "Rulează și: ${left[*]}. Cele pornite ca servicii le pune deoparte --replace; restul se scot din fișierul compozitorului." "Also running: ${left[*]}. --replace puts aside those that run as services; the others are started by your compositor's file."
[ -n "$CMD" ] && say "Taste: leagă  $CMD launcher ,  $CMD windows ,  $CMD settings" "Keys: bind  $CMD launcher ,  $CMD windows ,  $CMD settings"
say "Înapoi ca înainte:  $DIR/install.sh --remove" "Back as it was:  $DIR/install.sh --remove"

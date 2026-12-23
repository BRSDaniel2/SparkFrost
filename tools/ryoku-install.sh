#!/bin/sh
# Install or update SparkFrost in Ryoku as a subshell, with RyoStore's own
# checker: it builds the folder, checks it, and installs it with a receipt.
#
#   tools/ryoku-install.sh          install, or update after a change
#   tools/ryoku-install.sh --check  only check; changes nothing in Ryoku
#   tools/ryoku-install.sh --use    and switch the bar to SparkFrost
#
# Back to another bar: Ryoku Settings > Appearance > Bar, or
# `ryoku-shell barstyle orpheus`.
# Remove SparkFrost: `ryostore test --remove <the folder printed below>`.
set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
out="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/subshell"

python3 -I "$here/tools/pack-subshell.py" --out "$out"
case "${1:-}" in
--check) ryostore test --check "$out/sparkfrost" ;;
*) ryostore test "$out/sparkfrost" ;;
esac
if [ "${1:-}" = "--use" ]; then
    ryoku-shell barstyle sparkfrost
fi

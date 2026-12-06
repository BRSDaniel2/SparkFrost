#!/bin/sh
# Install or update SparkFrost in Ryoku through RyoStore's own transaction,
# so it gets a receipt and shows up in Ryoku Settings > Bar Studio.
#
#   tools/ryoku-install.sh          install, or update after a change
#   tools/ryoku-install.sh --use    and switch the bar to SparkFrost
#
# Back to another bar: pick it in Bar Studio, or `ryoku-shell barstyle qsbar`.
# Remove SparkFrost: `ryostore remove barstyles sparkfrost`.
set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
out="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/ryostore"

python3 -I "$here/tools/pack-store.py" --out "$out"
RYOSTORE_BASE="file://$out" ryostore install barstyles sparkfrost

if [ "${1:-}" = "--use" ]; then
    ryoku-shell barstyle sparkfrost
fi

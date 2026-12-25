#!/bin/sh
# Compile shaders/*.frag and *.vert into the .qsb files Qt 6's ShaderEffect loads,
# next to their sources. Run it after changing a shader; the .qsb files are
# committed so nobody needs the tool just to run SparkFrost.
#
# Needs qsb from qt6-shadertools, or point QSB at another copy:
#   QSB=/path/to/qsb tools/build-shaders.sh
set -eu

here=$(cd "$(dirname "$0")/.." && pwd)
qsb=${QSB:-}
if [ -z "$qsb" ]; then
    for candidate in qsb /usr/lib/qt6/bin/qsb /usr/lib64/qt6/bin/qsb /usr/libexec/qt6/qsb; do
        if command -v "$candidate" >/dev/null 2>&1; then
            qsb=$candidate
            break
        fi
    done
fi
if [ -z "$qsb" ]; then
    echo "qsb not found: install qt6-shadertools, or set QSB" >&2
    exit 1
fi

for src in "$here"/shaders/*.frag "$here"/shaders/*.vert; do
    [ -e "$src" ] || continue
    "$qsb" --glsl "100 es,120,150" -o "$src.qsb" "$src"
    echo "built shaders/$(basename "$src").qsb"
done

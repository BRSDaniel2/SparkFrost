#!/bin/sh
# Look for the mistakes that have brought the shell down, or made it draw
# without rest. Prints each one found and fails; says nothing else.
#
#   tools/lint.sh
cd "$(dirname "$0")/.." || exit 1
bad=0
look() { # what it means, pattern, folder...
    m=$1; p=$2; shift 2
    r=$(grep -rnE --include='*.qml' "$p" "$@" 2>/dev/null | grep -vE '^[^:]+:[0-9]+:[[:space:]]*//')
    [ -n "$r" ] || return 0
    bad=1
    printf '%s\n%s\n\n' "$m" "$r"
}
# Qt frees an animator's controller when its window hides or closes, then
# uses it (QQuickAnimatorProxyJob::updateState).
look "Animator types crash when their window goes away; use NumberAnimation:" '(Opacity|Scale|X|Y|Rotation|Uniform)Animator[[:space:]]*\{' .
# On its own it outlives its window, and Qt reads that window as it goes
# (QQuickItemPrivate::dirty). Make it a child and name it by its id.
look "ShaderEffectSource as the value of a property:" 'property [A-Za-z]+ [a-z][A-Za-z0-9]*:[[:space:]]*ShaderEffectSource' .
# One endless animation keeps its window drawing at the screen's full rate.
look "Endless animation; ride AmbientClock (Pulse) instead:" 'loops:[[:space:]]*Animation\.Infinite' .
# Quickshell.env() gives null, not "", for a variable that is not set.
look "An unset variable is null, not empty:" 'Quickshell\.env\([^)]*\)[[:space:]]*[!=]==[[:space:]]*""' .
# A missing optional module takes down every file that imports it.
look "Optional module imported outside its own file:" '^import Quickshell\.(Bluetooth|Hyprland|I3)' bar common panels settings notifications desktop
# A variable called gl becomes gl_1 on OpenGL, a reserved name: no shader.
grep -nE '(float|vec[234]|int) gl\b' shaders/*.frag shaders/*.glsl && { bad=1; echo "Rename the variable gl"; }
# NVIDIA's GLSL 1.20 has no integer %: the effect would never appear.
grep -nE '^[^/]*[a-z0-9)] % [a-z0-9(]' shaders/*.frag shaders/*.vert shaders/*.glsl && { bad=1; echo "No % in shaders"; }
# Nor clamp(), min(), max(), abs() or sign() of whole numbers.
grep -nE '\bint [a-z0-9_]+ = (clamp|min|max|abs|sign)\(' shaders/*.frag shaders/*.vert shaders/*.glsl && { bad=1; echo "Go through float() for these in shaders"; }
# Every shader needs its compiled twin.
for f in shaders/*.frag; do
    [ -e "$f.qsb" ] || { bad=1; echo "Not compiled: $f (tools/build-shaders.sh)"; }
done
grep -rhoE --include='*.qml' 'shaders/[a-z_]+\.frag\.qsb' . | sort -u | while read -r f; do
    [ -e "$f" ] || echo "Missing shader: $f"
done | grep . && bad=1
# The settings search knows every row and section.
sed -nE 's/^( {16}| {20})key: ("[A-Za-z_]+")$/\2/p' settings/SettingsCard.qml | sort -u | while read -r k; do
    grep -qE "(\[|key: )$k," settings/SettingsIndex.js || echo "Not in settings/SettingsIndex.js: $k"
done | grep . && bad=1
# Ryoku must accept the package.
box=$(mktemp -d)
python3 -I tools/pack-subshell.py --out "$box" > "$box/said" 2>&1 || { bad=1; cat "$box/said"; }
rm -rf -- "${box:?}"
exit $bad

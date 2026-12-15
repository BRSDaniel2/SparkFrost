#!/usr/bin/env bash
# Rebuild Quickshell for the Qt that is installed now (Arch, CachyOS and
# other pacman distributions).
#
# Quickshell uses Qt's private parts, so it must be built for exactly the Qt
# on the system. After a Qt update without a rebuilt Quickshell package the
# shell can crash at any moment ("Quickshell has crashed, likely due to a Qt
# version mismatch"). This builds Arch's own recipe for the Qt you have and
# installs it:
#
#   tools/rebuild-quickshell.sh          check, then rebuild if needed
#   tools/rebuild-quickshell.sh --force  rebuild even when it looks fine
#
# The package gets the repository's release with ".99" after it (0.3.2-1.1
# becomes 0.3.2-1.99): newer than the build it replaces, so `pacman -Syu`
# does not bring that one back, and older than any real rebuild the
# repository publishes later, which then replaces it as usual.
set -euo pipefail

work="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/quickshell-build"

command -v pacman >/dev/null || { echo "Doar pentru distribuții cu pacman (Arch, CachyOS). Pe altele recompilează pachetul cu uneltele distribuției."; exit 1; }
command -v makepkg >/dev/null || { echo "Lipsește makepkg (pachetul base-devel)."; exit 1; }

installed=$(pacman -Q quickshell 2>/dev/null | awk '{print $2}')
[ -n "$installed" ] || { echo "Quickshell nu e instalat din pacman."; exit 1; }
qt=$(pacman -Q qt6-base | awk '{print $2}' | cut -d- -f1)

# What Quickshell itself says about the Qt it was built for, from the newest
# log of any running instance.
built=""
if command -v qs >/dev/null; then
    for id in $(qs list --all 2>/dev/null | sed -n 's/^Instance \([^:]*\):.*/\1/p'); do
        built=$(qs log -i "$id" --tail 400 2>/dev/null | sed -n 's/.*built against Qt \([0-9.]*\).*/\1/p' | head -n1 || true)
        [ -n "$built" ] && break
    done
fi

echo "Quickshell instalat: $installed"
echo "Qt pe sistem:        $qt"
[ -n "$built" ] && echo "Quickshell compilat pentru Qt $built"

if [ "${1:-}" != "--force" ] && { [ -z "$built" ] || [ "$built" = "$qt" ]; }; then
    echo "Nu e nevoie de recompilare (folosește --force ca s-o faci oricum)."
    exit 0
fi

repo=$(pacman -Si quickshell 2>/dev/null | awk -F': ' '/^Version/{print $2; exit}')
[ -n "$repo" ] || repo="$installed"
pkgver=${repo%-*}
rel=${repo##*-}
newrel="${rel%%.*}.99"

mkdir -p "$work"
cd "$work"
rm -rf quickshell
git clone --depth 1 https://gitlab.archlinux.org/archlinux/packaging/packages/quickshell.git
cd quickshell
grep -q "^pkgver=$pkgver$" PKGBUILD || echo "Atenție: rețeta Arch e pentru alt pkgver decât $pkgver; se compilează versiunea din rețetă."
sed -i "s/^pkgrel=.*/pkgrel=$newrel/" PKGBUILD

echo "Compilez Quickshell (câteva minute). La sfârșit makepkg îți cere parola pentru instalare."
makepkg -si --noconfirm

echo
echo "Gata. Repornește shell-ul:"
echo "  systemctl --user restart ryoku-shell.service   # în Ryoku"
echo "  sau repornește qs -p ~/sparkfrost               # fără Ryoku"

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
# The package keeps the version of the one in the repository (0.3.2-1.1 stays
# 0.3.2-1.1): `pacman -Syu` sees nothing newer and leaves it alone, and any
# rebuild the repository publishes later (1.2, 2, a new Quickshell) replaces
# it as usual. A package built by hand with a higher release (0.3.2-2) is
# brought back to the repository's numbering, so those rebuilds reach it.
set -euo pipefail

work="${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/quickshell-build"

command -v pacman >/dev/null || { echo "Doar pentru distribuții cu pacman (Arch, CachyOS). Pe altele recompilează pachetul cu uneltele distribuției."; exit 1; }
command -v makepkg >/dev/null || { echo "Lipsește makepkg (pachetul base-devel)."; exit 1; }
command -v git >/dev/null || { echo "Lipsește git."; exit 1; }

installed=$(pacman -Q quickshell 2>/dev/null | awk '{print $2}' || true)
[ -n "$installed" ] || { echo "Quickshell nu e instalat din pacman (pentru quickshell-git din AUR reinstalează pachetul din AUR)."; exit 1; }
qt=$(pacman -Q qt6-base | awk '{print $2}' | cut -d- -f1)

echo "Quickshell instalat: $installed"
echo "Qt pe sistem:        $qt"

# Ask the installed Quickshell itself: whether it starts at all, and the Qt
# it was built for, compared with the Qt it loads now.
need=0
if ! out=$(qs --version 2>&1); then
    echo "Quickshell nu mai pornește: $(printf '%s' "$out" | head -n 1)"
    need=1
else
    pair=$(qs --private-check-compat 2>/dev/null | sed -n 's/.*built against Qt \([0-9.]*\) but the system has updated to Qt \([0-9.]*\).*/\1 \2/p' || true)
    if [ -n "$pair" ]; then
        echo "Quickshell e compilat pentru Qt ${pair% *}, sistemul are Qt ${pair#* }."
        need=1
    fi
fi

if [ "${1:-}" != "--force" ] && [ "$need" -eq 0 ]; then
    echo "Quickshell se potrivește cu Qt-ul instalat: nu e nevoie de recompilare."
    echo "(Folosește --force ca s-o faci oricum.)"
    exit 0
fi

repo=$(pacman -Si quickshell 2>/dev/null | awk -F': ' '/^Version/{print $2; exit}' || true)
[ -n "$repo" ] || repo="$installed"
pkgver=${repo%-*}
rel=${repo##*-}

mkdir -p "$work"
cd "$work"
rm -rf quickshell
git clone --depth 1 https://gitlab.archlinux.org/archlinux/packaging/packages/quickshell.git
cd quickshell
grep -q "^pkgver=$pkgver$" PKGBUILD || echo "Atenție: rețeta Arch e pentru alt pkgver decât $pkgver; se compilează versiunea din rețetă."
sed -i "s/^pkgrel=.*/pkgrel=$rel/" PKGBUILD

echo "Compilez Quickshell (câteva minute). La sfârșit makepkg cere parola pentru instalare."
makepkg -si --noconfirm

echo
echo "Gata. Repornește shell-ul ca să folosească pachetul nou:"
echo "  ryoku reload                                  # în Ryoku"
echo "  qs kill -p ~/sparkfrost; qs -p ~/sparkfrost -d   # fără Ryoku"

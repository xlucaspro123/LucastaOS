#!/usr/bin/env bash
# Experimental local build only. Does not install the resulting package.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: $0 MACSHELL_CHECKOUT NEW_OUTPUT_DIR" >&2; exit 2; }
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
src=$(realpath "$1")
out=$(realpath -m "$2")
[[ ! -e "$out" && ! -L "$out" ]]
command -v rpmbuild >/dev/null
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
bash "$root/scripts/stage-desktop.sh" "$src" "$work/lucasta-desktop-0.0.1"
mkdir -p "$work/rpm/"{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
tar -czf "$work/rpm/SOURCES/lucasta-desktop-0.0.1.tar.gz" -C "$work" lucasta-desktop-0.0.1
rpmbuild -bb --define "_topdir $work/rpm" "$root/packages/lucasta-desktop.spec"
mkdir -- "$out"
find "$work/rpm/RPMS" -name '*.rpm' -exec cp -t "$out" {} +
compgen -G "$out/*.rpm" >/dev/null
echo "Experimental RPM built; do not distribute until licenses and runtime are reviewed."

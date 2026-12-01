#!/usr/bin/env bash
# Stage an already downloaded, pinned Git checkout into a NEW packaging directory.
# Never installs packages or changes user dotfiles.
set -euo pipefail
if [[ $# != 2 ]]; then
  echo "Usage: bash scripts/stage-macshell.sh SOURCE_CHECKOUT NEW_STAGING_DIR" >&2
  exit 2
fi
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
expected=$(sed -n 's/^commit=//p' "$root/packages/macshell.lock")
[[ "$expected" =~ ^[a-f0-9]{40}$ ]]
src=$(realpath "$1")
dest=$2
[[ "$(git -C "$src" rev-parse HEAD)" == "$expected" ]]
[[ -z "$(git -C "$src" status --porcelain --untracked-files=all)" ]]
[[ ! -e "$dest" && ! -L "$dest" ]]
for file in MacShell/shell.qml MacLock/shell.qml LICENSE; do
  [[ -f "$src/$file" ]] || { echo "Missing $file" >&2; exit 1; }
done
mkdir -- "$dest"
mkdir -p -- "$dest/usr/share/lucasta/quickshell" "$dest/usr/share/licenses/macshell"
git -C "$src" archive "$expected" MacShell MacLock | tar -x -C "$dest/usr/share/lucasta/quickshell"
git -C "$src" show "$expected:LICENSE" > "$dest/usr/share/licenses/macshell/LICENSE"
printf '%s\n' "$expected" > "$dest/usr/share/lucasta/macshell-revision"
echo "Staged original files; not an installed or tested desktop."

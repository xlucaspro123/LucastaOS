#!/usr/bin/env bash
# Verify pinned candidate inputs before any runtime provisioning.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: $0 RPM_DIRECTORY PUBLIC_KEY" >&2; exit 2; }
dir=$(realpath "$1")
key=$(realpath "$2")
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
expected=CE4F9876716F2756FE6A576AA5B5F0CF64407CDC
actual=$(gpg --batch --show-keys --with-colons "$key" | awk -F: '$1=="fpr" && !seen++ {print $10}')
[[ "$actual" == "$expected" ]]
(cd "$dir" && sha256sum --strict -c "$root/packages/candidate-observed.sha256")
db=$(mktemp -d)
trap 'rm -rf -- "$db"' EXIT
rpm --dbpath "$db" --initdb
rpm --dbpath "$db" --import "$key"
while read -r hash name; do
  rpmkeys --dbpath "$db" --checksig --verbose "$dir/$name"
done < "$root/packages/candidate-observed.sha256"
echo 'Observed candidate identity confirmed; independent trust review is still required.'

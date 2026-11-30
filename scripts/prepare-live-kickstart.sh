#!/usr/bin/env bash
# Prepare a reviewable Kickstart from an official Fedora live base.
# No installation, partitioning, or image building is performed.
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: $0 FEDORA_LIVE_BASE NEW_OUTPUT_FILE" >&2; exit 2; }
base=$(realpath "$1")
out=$2
[[ -f "$base" && ! -e "$out" && ! -L "$out" ]]
command -v ksflatten >/dev/null
command -v ksvalidator >/dev/null
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
(cd "$(dirname "$base")" && ksflatten -c "$base" -o "$work/base.ks")
ksvalidator "$work/base.ks"
# A draft only: avoid adding a third-party repository until its trust review passes.
cp --no-clobber "$work/base.ks" "$out"
printf 'Validated flattened Fedora base: %s\n' "$out"
echo 'Desktop package injection and ISO construction are not performed.'

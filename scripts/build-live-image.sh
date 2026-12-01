#!/usr/bin/env bash
# Run only inside an isolated Fedora 45 builder. No physical disk target.
# Reviewed RPM repository must be prepared separately and mounted read-only.
set -euo pipefail
[[ $# == 1 ]] || { echo "Usage: $0 NEW_OUTPUT_DIRECTORY" >&2; exit 2; }
out=$(realpath -m "$1")
[[ ! -e "$out" && ! -L "$out" ]]
test -f /reviewed-rpms/repodata/repomd.xml
test -s /reviewed-rpms/SHA256SUMS
# The reviewed manifest is an input from the separate approval process,
# never auto-generated from untrusted downloads.
(cd /reviewed-rpms && sha256sum --strict -c SHA256SUMS)
test -s /reviewed-rpms/APPROVED
command -v livemedia-creator
command -v ksvalidator
ksvalidator kickstart/genesis-live.ks
mkdir -- "$out"
livemedia-creator --no-virt --make-iso --ks "$(realpath kickstart/genesis-live.ks)" --resultdir "$out/result" --project LucastaOS --releasever 45 --volid LUCASTA_GENESIS --iso-name genesis-live-experimental.iso --logfile "$out/build.log"
find "$out/result" -name '*.iso' -type f -print
test -n "$(find "$out/result" -name '*.iso' -type f -print -quit)"
find "$out/result" -name '*.iso' -type f -exec sha256sum {} + > "$out/SHA256SUMS"
echo 'Experimental image created; boot and desktop validation still required.'

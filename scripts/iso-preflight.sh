#!/usr/bin/env bash
# Read-only check of an image builder. Does not create images or touch disks.
set -u
fail=0
for cmd in lorax livemedia-creator ksvalidator ksflatten; do
  if command -v "$cmd" >/dev/null; then printf 'OK %s\n' "$cmd"; else printf 'MISS %s\n' "$cmd"; fail=1; fi
done
printf '\nAvailable disk space:\n'
df -h .
printf '\nVirtualization device:\n'
if [[ -c /dev/kvm && -r /dev/kvm && -w /dev/kvm ]]; then echo 'KVM device accessible'; else echo 'KVM unavailable to current user; native builder or VM may be needed'; fi
echo 'Preflight is informational; signing, repository trust and live base still require review.'
exit "$fail"

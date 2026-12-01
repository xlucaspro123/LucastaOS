#!/usr/bin/env bash
# Validate the composition without installing community RPMs.
set -euo pipefail
recipe=kickstart/genesis-live.ks
ksvalidator "$recipe"
for pkg in lucasta-desktop hyprland quickshell dolphin kitty NetworkManager pipewire wireplumber sddm; do
  grep -Fxq "$pkg" "$recipe"
done
if grep -Eq '^[[:space:]]*(clearpart|autopart|ignoredisk|part|partition|zerombr)([[:space:]]|$)' "$recipe"; then
  echo 'Unexpected disk directives' >&2; exit 1
fi
# Only reviewed local packages are accepted for a future build.
test -f packages/macshell.lock
grep -q '^commit=' packages/macshell.lock
echo 'Live package composition and safety constraints validated; no image built.'

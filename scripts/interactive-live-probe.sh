#!/usr/bin/env bash
# Read-only CI probe. Never starts a session, modifies disks or powers off.
set -euo pipefail
echo GENESIS_INTERACTIVE_PROBE_STARTED
for i in $(seq 1 120); do
  if (( i % 15 == 1 )); then loginctl list-sessions --no-pager; fi
  while read -r sid uid user rest; do
    [[ "$user" == genesis ]] || continue
    [[ "$(loginctl show-session "$sid" -p Type --value)" == wayland ]] || continue
    [[ "$(loginctl show-session "$sid" -p Active --value)" == yes ]] || continue
    runtime="/run/user/$uid"
    for instance in "$runtime"/hypr/*; do
      [[ -d "$instance" ]] || continue
      if runuser -u genesis -- env XDG_RUNTIME_DIR="$runtime" HYPRLAND_INSTANCE_SIGNATURE="${instance##*/}" timeout 8s hyprctl -j clients | python3 -c 'import json,sys; assert any(c.get("mapped") and c.get("title")=="Lucasta First Setup" for c in json.load(sys.stdin))'; then
        echo GENESIS_INTERACTIVE_SESSION_READY
        sleep 15
        if loginctl show-session "$sid" -p Active --value | grep -qx yes; then
          echo GENESIS_INTERACTIVE_SESSION_PERSISTED
          exit 0
        fi
      fi
    done
  done < <(loginctl list-sessions --no-legend --no-pager)
  sleep 2
done
echo GENESIS_INTERACTIVE_SESSION_FAILED
journalctl -b -u sddm.service --no-pager -n 80 || true
exit 1

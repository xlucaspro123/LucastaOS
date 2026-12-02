#!/usr/bin/env bash
# CI probe only. Writes synthetic preferences in the volatile live user profile.
# Never modifies block devices or powers off.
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
          # Use the same preferences backend as the UI. This does not test button clicks.
          runuser -u genesis -- env HOME=/home/genesis XDG_CONFIG_HOME=/home/genesis/.config /usr/bin/python3 /usr/libexec/lucasta/apply-setup.py System "#a855f7" dark
          # Close only the identified first-run instance, letting start-macshell continue.
          client=$(runuser -u genesis -- env XDG_RUNTIME_DIR="$runtime" HYPRLAND_INSTANCE_SIGNATURE="${instance##*/}" timeout 8s hyprctl -j clients | python3 -c 'import json,sys; a=[c["address"] for c in json.load(sys.stdin) if c.get("mapped") and c.get("title")=="Lucasta First Setup"]; assert len(a)==1; print(a[0])')
          # Use the process ID from the mapped onboarding window, not legacy dispatch syntax.
          setup_pid=$(runuser -u genesis -- env XDG_RUNTIME_DIR="$runtime" HYPRLAND_INSTANCE_SIGNATURE="${instance##*/}" timeout 8s hyprctl -j clients | python3 -c 'import json,sys; a=[c["pid"] for c in json.load(sys.stdin) if c.get("mapped") and c.get("title")=="Lucasta First Setup"]; assert len(a)==1 and a[0]>1; print(a[0])')
          test "$(stat -c %u "/proc/$setup_pid")" = "$uid"
          grep -azFq '/usr/share/lucasta/quickshell/FirstSetup/shell.qml' "/proc/$setup_pid/cmdline"
          runuser -u genesis -- kill -TERM "$setup_pid"
          ready=0
          for attempt in $(seq 1 45); do
            if runuser -u genesis -- env XDG_RUNTIME_DIR="$runtime" HYPRLAND_INSTANCE_SIGNATURE="${instance##*/}" timeout 8s hyprctl -j layers | python3 -c 'import json,sys; n={x.get("namespace") for m in json.load(sys.stdin).values() for l in m.get("levels",{}).values() for x in l}; assert {"macbar","macdock"} <= n'; then ready=1; break; fi
            sleep 2
          done
          test "$ready" = 1
          echo GENESIS_INTERACTIVE_MACSHELL_READY
          for sample in $(seq 1 12); do
            sleep 10
            loginctl show-session "$sid" -p Active --value | grep -qx yes
            runuser -u genesis -- env XDG_RUNTIME_DIR="$runtime" HYPRLAND_INSTANCE_SIGNATURE="${instance##*/}" timeout 8s hyprctl -j layers | python3 -c 'import json,sys; n={x.get("namespace") for m in json.load(sys.stdin).values() for l in m.get("levels",{}).values() for x in l}; assert {"macbar","macdock"} <= n'
            echo "GENESIS_DESKTOP_SAMPLE_OK $sample/12"
          done
          echo GENESIS_INTERACTIVE_DESKTOP_SOAK_OK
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

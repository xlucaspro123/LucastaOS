#!/usr/bin/env bash
# CI probe only. Writes synthetic preferences in the volatile live user profile.
# Never modifies block devices or powers off.
set -euo pipefail
trap 'rc=$?; if (( rc != 0 )); then echo GENESIS_INTERACTIVE_DESKTOP_FAILED; journalctl -b -u sddm.service --no-pager -n 40 || true; tail -n 80 /home/genesis/.local/state/lucasta/macshell.log || true; fi' EXIT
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
          # Distinguish IPC transport errors from a valid response with missing layers.
          check_layers() {
            local response
            if ! response=$(runuser -u genesis -- env XDG_RUNTIME_DIR="$runtime" HYPRLAND_INSTANCE_SIGNATURE="${instance##*/}" timeout 20s hyprctl -j layers); then
              echo GENESIS_IPC_COMMAND_FAILED
              return 1
            fi
            printf '%s\n' "$response" | python3 -c 'import json,sys
try:
    data=json.load(sys.stdin)
except ValueError:
    print("GENESIS_IPC_INVALID_JSON", file=sys.stderr)
    sys.exit(2)
names={x.get("namespace") for m in data.values() for l in m.get("levels",{}).values() for x in l}
if not {"macbar","macdock"} <= names:
    print("GENESIS_MISSING_LAYERS", sorted(str(n) for n in names), file=sys.stderr)
    sys.exit(3)'
          }
          ready=0
          deadline=$((SECONDS + 240))
          while (( SECONDS < deadline )); do
            if check_layers; then ready=1; break; fi
            sleep 2
          done
          if [[ "$ready" != 1 ]]; then echo GENESIS_INTERACTIVE_DESKTOP_FAILED; exit 1; fi
          echo GENESIS_INTERACTIVE_MACSHELL_READY
          echo "GENESIS_MACSHELL_READY_AT_SECONDS $SECONDS"
          echo GENESIS_PERFORMANCE_BEGIN
          grep -E '^(MemTotal|MemAvailable|SwapTotal|SwapFree):' /proc/meminfo
          cat /proc/swaps
          zramctl || true
          echo GENESIS_PERFORMANCE_END
          for sample in $(seq 1 12); do
            sleep 10
            loginctl show-session "$sid" -p Active --value | grep -qx yes
            # Require a successful sample, but allow one brief IPC stall under TCG.
            if ! check_layers; then
              echo "GENESIS_DESKTOP_SAMPLE_RETRY $sample/12"
              sleep 3
              if ! check_layers; then
                echo GENESIS_INTERACTIVE_DESKTOP_FAILED
                exit 1
              fi
            fi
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

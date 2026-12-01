#!/usr/bin/env bash
# Runs only in the disposable QEMU guest, via the diagnostic systemd service.
set -euo pipefail
export HOME=/home/genesis XDG_RUNTIME_DIR=/run/user/10001
export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=Hyprland QT_QPA_PLATFORM=wayland
export LIBGL_ALWAYS_SOFTWARE=1 LIBSEAT_BACKEND=seatd
mkdir -p "$HOME/.cache/hyprland"
out="$HOME/results"
mkdir -p "$out"
exec > >(tee "$out/guest-session.log") 2>&1
echo GENESIS_DESKTOP_GUEST_STARTED
ls -l /dev/dri || true
/usr/libexec/lucasta/start-session > "$out/session.log" 2>&1 &
pid=$!
cleanup(){
  status=$?
  trap - EXIT
  cp -a "$XDG_RUNTIME_DIR/hypr" "$out/hypr-runtime" 2>/dev/null || true
  cp -a "$HOME/.local/state/lucasta/." "$out/" 2>/dev/null || true
  for log in session.log first-setup.log macshell.log; do
    if [[ -f "$out/$log" ]]; then echo "=== $log ==="; tail -n 100 "$out/$log"; fi
  done
  kill "$pid" 2>/dev/null || true
  wait "$pid" 2>/dev/null || true
  exit "$status"
}
trap cleanup EXIT
ready=0
for i in $(seq 1 60); do
  kill -0 "$pid" || exit 1
  instance=$(find "$XDG_RUNTIME_DIR/hypr" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | head -n1 || true)
  if [[ -n "$instance" ]]; then
    export HYPRLAND_INSTANCE_SIGNATURE="$instance"
    if hyprctl -j monitors > "$out/monitors.json" 2>/dev/null && python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))' "$out/monitors.json"; then ready=1; break; fi
  fi
  sleep 1
done
[[ "$ready" == 1 ]]
echo GENESIS_HYPRLAND_OUTPUT_READY
hyprctl configerrors > "$out/config-errors.txt"
cat "$out/config-errors.txt"
socket=$(find "$XDG_RUNTIME_DIR" -maxdepth 1 -type s -name 'wayland-*' -printf '%f\n' | head -n1)
test -n "$socket"
export WAYLAND_DISPLAY="$socket"
dbus-update-activation-environment XDG_RUNTIME_DIR WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE || true
# Save the first frame before potentially slow IPC queries.
for i in $(seq 1 3); do
  if timeout 20s grim "$out/initial-frame.png" && test -s "$out/initial-frame.png"; then break; fi
  sleep 2
done
test -s "$out/initial-frame.png"
for query in clients layers; do
  for i in $(seq 1 3); do
    if timeout 20s hyprctl -j "$query" > "$out/$query.json" && python3 -m json.tool "$out/$query.json" >/dev/null; then break; fi
    sleep 2
  done
  python3 -m json.tool "$out/$query.json" >/dev/null
  cat "$out/$query.json"
done
echo GENESIS_DESKTOP_FRAME_CAPTURED
# Transfer evidence through the serial log as a fallback if disk extraction fails.
echo GENESIS_FRAME_BASE64_BEGIN
base64 -w 76 "$out/initial-frame.png"
echo GENESIS_FRAME_BASE64_END
sync
# First Setup and MacShell are separate readiness gates.

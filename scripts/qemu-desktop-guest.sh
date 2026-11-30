#!/usr/bin/env bash
# Runs only in the disposable QEMU guest, via the diagnostic systemd service.
set -euo pipefail
export HOME=/home/genesis XDG_RUNTIME_DIR=/run/user/10001
export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=Hyprland
export LIBGL_ALWAYS_SOFTWARE=1 LIBSEAT_BACKEND=seatd
mkdir -p "$HOME/.cache/hyprland"
out="$HOME/results"
mkdir -p "$out"
exec > >(tee "$out/guest-session.log") 2>&1
echo GENESIS_DESKTOP_GUEST_STARTED
ls -l /dev/dri || true
/usr/libexec/lucasta/start-session > "$out/session.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; cat "$out/session.log" || true' EXIT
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
sleep 10
hyprctl -j clients | tee "$out/clients.json"
hyprctl -j layers | tee "$out/layers.json"
grim "$out/initial-frame.png"
test -s "$out/initial-frame.png"
echo GENESIS_DESKTOP_FRAME_CAPTURED
# First Setup and MacShell are separate readiness gates.

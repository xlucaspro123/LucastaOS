#!/usr/bin/env bash
# Run as an ordinary user inside a disposable, provisioned guest only.
set -euo pipefail
[[ $(id -u) != 0 ]]
: "${XDG_RUNTIME_DIR:?}"
out=$(realpath "$1")
test -d "$out"
command -v Hyprland hyprctl qs grim dbus-run-session
rpm -q hyprland quickshell lucasta-desktop
export QT_QPA_PLATFORM=wayland
export LIBGL_ALWAYS_SOFTWARE=1
# Nested Wayland compositor, no host GPU or display socket required.
unset AQ_BACKENDS WLR_BACKENDS WLR_LIBINPUT_NO_DEVICES
export AQ_NO_MODIFIERS=1
mkdir -p "$HOME/.cache/hyprland"
pid=""
weston_pid=""
cleanup(){
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  if [[ -n "$weston_pid" ]]; then kill "$weston_pid" 2>/dev/null || true; wait "$weston_pid" 2>/dev/null || true; fi
}
trap cleanup EXIT
weston --backend=headless-backend.so --renderer=gl --socket=genesis-parent --width=1280 --height=720 --idle-time=0 > "$out/weston.log" 2>&1 &
weston_pid=$!
for i in $(seq 1 20); do
  kill -0 "$weston_pid" || { cat "$out/weston.log"; exit 1; }
  [[ ! -S "$XDG_RUNTIME_DIR/genesis-parent" ]] || break
  sleep 1
done
test -S "$XDG_RUNTIME_DIR/genesis-parent"
export WAYLAND_DISPLAY=genesis-parent
/usr/libexec/lucasta/start-session > "$out/session.log" 2>&1 &
pid=$!
for i in $(seq 1 60); do
  kill -0 "$pid"
  instance=$(find "$XDG_RUNTIME_DIR/hypr" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | head -n1 || true)
  if [[ -n "$instance" ]]; then export HYPRLAND_INSTANCE_SIGNATURE="$instance"; hyprctl version > "$out/hyprland-version.txt" 2>&1 && break; fi
  sleep 1
done
hyprctl version
hyprctl -j monitors > "$out/monitors.json"
if ! python3 -c 'import json,sys; assert len(json.load(open(sys.argv[1]))) > 0' "$out/monitors.json"; then
  hyprctl output create headless
  sleep 2
  hyprctl -j monitors > "$out/monitors.json"
fi
python3 -c 'import json,sys; assert len(json.load(open(sys.argv[1]))) > 0' "$out/monitors.json"
hyprctl configerrors > "$out/config-errors.txt"
if [[ -s "$out/config-errors.txt" ]] && grep -q "[^[:space:]]" "$out/config-errors.txt"; then cat "$out/config-errors.txt"; exit 1; fi
# First Setup is intentionally not bypassed. Automated interaction is a later gate.
# Capture the initial compositor frame, and collect evidence without claiming shell readiness.
socket=$(find "$XDG_RUNTIME_DIR" -maxdepth 1 -type s -name 'wayland-*' -printf '%f\n' | head -n1)
test -n "$socket"
export WAYLAND_DISPLAY="$socket"
sleep 5
hyprctl -j clients > "$out/clients.json"
hyprctl -j layers > "$out/layers.json"
state="${XDG_STATE_HOME:-$HOME/.local/state}/lucasta"
for log in first-setup.log macshell.log; do
  [[ ! -f "$state/$log" ]] || cp "$state/$log" "$out/"
done
grim "$out/initial-frame.png"
test -s "$out/initial-frame.png"
kill -0 "$pid"
echo 'Compositor frame captured; inspect logs and validate First Setup and MacShell separately.'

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
# Diagnostic guest uses a private D-Bus session, not a normal systemd user session.
pipewire > "$out/pipewire.log" 2>&1 &
for i in $(seq 1 15); do
  [[ -S "$XDG_RUNTIME_DIR/pipewire-0" ]] && break
  sleep 1
done
test -S "$XDG_RUNTIME_DIR/pipewire-0"
wireplumber > "$out/wireplumber.log" 2>&1 &
pipewire-pulse > "$out/pipewire-pulse.log" 2>&1 &
echo GENESIS_PIPEWIRE_SOCKET_READY
# Test the original shell separately from the interactive onboarding in this disposable guest.
if grep -Eq 'genesis.test=(macshell|installer)( |$)' /proc/cmdline; then
  /usr/bin/python3 /usr/libexec/lucasta/apply-setup.py System "#a855f7" dark
  echo GENESIS_TEST_PREFS_SEEDED
fi
ls -l /dev/dri || true
/usr/libexec/lucasta/start-session > "$out/session.log" 2>&1 &
pid=$!
cleanup(){
  status=$?
  trap - EXIT
  find "$XDG_RUNTIME_DIR/hypr" -name hyprland.log -type f -exec cp {} "$out/hyprland.log" \; 2>/dev/null || true
  cp -a "$HOME/.local/state/lucasta/." "$out/" 2>/dev/null || true
  for log in installer.log session.log first-setup.log macshell.log pipewire.log wireplumber.log pipewire-pulse.log; do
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
# Give the original shell time to load its QML and shaders in software rendering.
if grep -qw genesis.test=macshell /proc/cmdline; then
  # Wait for both actual panel namespaces, not just a fixed startup delay.
  for i in $(seq 1 45); do
    if timeout 8s hyprctl -j layers > "$out/layers-poll.json" && python3 - "$out/layers-poll.json" <<'PY'
import json, sys
names = {item.get("namespace", "") for monitor in json.load(open(sys.argv[1])).values() for level in monitor.get("levels", {}).values() for item in level}
print("Observed layers:", sorted(names))
sys.exit(0 if {"macdock", "macbar"} <= names else 1)
PY
    then break; fi
    sleep 2
  done
fi
# Inspect shader outputs before screenshot capture, which can stall under TCG.
if grep -qw genesis.test=macshell /proc/cmdline; then
  for shader in macbar/liquidglass.frag.qsb macdock/liquidglass.frag.qsb macdock/dockglass.frag.qsb; do
    if test -s "$HOME/.config/$shader"; then echo "GENESIS_SHADER_PRESENT $shader"; else echo "GENESIS_SHADER_MISSING $shader"; fi
  done
fi
# Launch the actual packaged installer in the isolated guest.
if grep -qw genesis.test=installer /proc/cmdline; then
  GENESIS_INSTALLER_SMOKE=1 qs -p /usr/share/lucasta/quickshell/Installer/shell.qml > "$out/installer.log" 2>&1 &
  installer_pid=$!
  installer_ready=0
  for i in $(seq 1 90); do
    kill -0 "$installer_pid" || { cat "$out/installer.log"; exit 1; }
    if timeout 8s hyprctl -j clients > "$out/installer-clients.json" && grep -q GENESIS_INSTALLER_PLAN_READY "$out/installer.log" && python3 -c 'import json,sys; assert any("Instalar Lucasta OS" in c.get("title","") and c.get("mapped",False) for c in json.load(open(sys.argv[1])))' "$out/installer-clients.json"; then
      installer_ready=1
      break
    fi
    sleep 2
  done
  cat "$out/installer.log"
  test "$installer_ready" = 1
  echo GENESIS_INSTALLER_WINDOW_READY
fi
# Save the first frame before potentially slow IPC queries.
for i in $(seq 1 3); do
  if timeout 45s grim "$out/initial-frame.png" && test -s "$out/initial-frame.png"; then break; fi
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
# Preserve the image even when the panel readiness assertion fails.
sync
# Serial fallback is bounded to avoid flooding journald on complex frames.
if [[ $(stat -c %s "$out/initial-frame.png") -le 131072 ]]; then
echo GENESIS_FRAME_BASE64_BEGIN
base64 -w 76 "$out/initial-frame.png" || true
echo GENESIS_FRAME_BASE64_END
fi
sync
if grep -qw genesis.test=macshell /proc/cmdline; then
  python3 - "$out/layers.json" <<'PY'
import json, sys
layers = json.load(open(sys.argv[1]))
names = {item.get("namespace", "") for monitor in layers.values() for level in monitor.get("levels", {}).values() for item in level}
print("MacShell layer namespaces:", sorted(names))
assert any("macdock" in name.lower() for name in names), "MacDock not visible"
assert any("macbar" in name.lower() for name in names), "MacBar not visible"
PY
  echo GENESIS_MACSHELL_LAYERS_READY

fi
# First Setup and MacShell are separate readiness gates.

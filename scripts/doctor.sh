#!/usr/bin/env bash
# Read-only diagnostic; does not install or change configuration.
set -u
missing=0
printf 'Lucasta OS | Genesis diagnostic\n'
if [[ -r /etc/os-release ]]; then cat /etc/os-release; fi
for cmd in git bash hyprctl qs nmcli wpctl; do
  if command -v "$cmd" >/dev/null 2>&1; then
    printf 'OK   %s\n' "$cmd"
  else
    printf 'MISS %s\n' "$cmd"
    missing=1
  fi
done
if command -v hyprctl >/dev/null 2>&1; then hyprctl version || true; fi
if command -v qs >/dev/null 2>&1; then qs --version || true; fi
if [[ -n ${WSL_DISTRO_NAME:-} ]]; then printf 'WSL detected: not a native desktop test.\n'; fi
if [[ -z ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then printf 'No active Hyprland session detected.\n'; fi
exit "$missing"

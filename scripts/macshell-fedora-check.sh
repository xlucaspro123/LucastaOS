#!/usr/bin/env bash
# Non-mutating check of the pinned MacShell runtime's Fedora dependencies.
set -euo pipefail
missing=0
for cmd in qs hyprctl start-hyprland curl tar xdg-open; do
  if command -v "$cmd" >/dev/null; then printf 'required command OK: %s\n' "$cmd"; else printf 'required command MISSING: %s\n' "$cmd"; missing=1; fi
done
for pkg in qt6-qtdeclarative qt6-qtwayland qt6-qtsvg qt6-qtshadertools qt6-qtmultimedia upower mesa-dri-drivers xdg-desktop-portal-hyprland polkit; do
  if rpm -q "$pkg"; then :; else missing=1; fi
done
for cmd in pw-play wpctl pactl wl-copy grim slurp nmcli bluetoothctl brightnessctl playerctl notify-send; do
  if command -v "$cmd" >/dev/null; then printf 'optional command OK: %s\n' "$cmd"; else printf 'optional command absent: %s\n' "$cmd"; fi
done
test "$missing" = 0
echo GENESIS_MACSHELL_FEDORA_REQUIRED_PRESENT

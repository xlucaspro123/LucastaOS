#!/usr/bin/env bash
set -euo pipefail
[[ $# == 2 ]] || { echo "Usage: $0 SOURCE_CHECKOUT NEW_STAGE" >&2; exit 2; }
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
bash "$root/scripts/stage-macshell.sh" "$1" "$2"
dest=$2
install -Dm644 "$root/configs/hypr/hyprland.lua" "$dest/usr/share/lucasta/defaults/hyprland.lua"
install -Dm644 "$root/configs/session/lucasta.desktop" "$dest/usr/share/wayland-sessions/lucasta.desktop"
install -Dm755 "$root/scripts/start-session" "$dest/usr/libexec/lucasta/start-session"
install -Dm755 "$root/scripts/start-macshell" "$dest/usr/libexec/lucasta/start-macshell"
install -Dm644 "$root/setup/shell.qml" "$dest/usr/share/lucasta/quickshell/FirstSetup/shell.qml"
install -Dm755 "$root/setup/apply-setup.py" "$dest/usr/libexec/lucasta/apply-setup.py"
install -Dm755 "$root/setup/import-font.py" "$dest/usr/libexec/lucasta/import-font.py"
install -Dm644 "$root/configs/session/lucasta-fonts.desktop" "$dest/usr/share/applications/lucasta-fonts.desktop"
install -Dm644 "$root/setup/Settings.qml" "$dest/usr/share/lucasta/quickshell/FirstSetup/Settings.qml"
install -Dm755 "$root/setup/settings-state.py" "$dest/usr/libexec/lucasta/settings-state.py"
install -Dm644 "$root/installer/shell.qml" "$dest/usr/share/lucasta/quickshell/Installer/shell.qml"
install -Dm644 "$root/configs/session/lucasta-installer.desktop" "$dest/usr/share/applications/lucasta-installer.desktop"
install -Dm755 "$root/installer/storage-inventory.py" "$dest/usr/libexec/lucasta/storage-inventory.py"
install -Dm755 "$root/installer/storage-plan.py" "$dest/usr/libexec/lucasta/storage-plan.py"
echo "Experimental desktop tree staged; not installed."

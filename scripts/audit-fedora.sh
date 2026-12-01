#!/usr/bin/env bash
# Queries enabled package repositories; does not install packages.
set -euo pipefail
source /etc/os-release
if [[ "$ID" != fedora ]]; then echo 'Run inside Fedora.' >&2; exit 2; fi
printf 'Fedora %s\n' "$VERSION_ID"
for pkg in hyprland quickshell qt6-qtbase qt6-qtdeclarative qt6-qtwayland qt6-qtshadertools hyprlock pipewire wireplumber NetworkManager; do
  printf '\n--- %s ---\n' "$pkg"
  result=$(dnf -q repoquery --available --latest-limit=1 --queryformat '%{name} %{version}-%{release} %{arch}' "$pkg")
  if [[ -z "$result" ]]; then
    printf 'NOT FOUND: %s\n' "$pkg"
  else
    printf '%s\n' "$result"
  fi
done
printf '\nAudit only: compare versions with packages/requirements.tsv. No compatibility guarantee.\n'

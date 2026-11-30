#!/usr/bin/env bash
# Experimental provisioning inside a disposable guest ONLY.
# Requires separately reviewed repository and explicit approval.
set -euo pipefail
[[ $(id -u) == 0 ]]
[[ -f /run/lucasta-disposable-guest ]]
test -s /reviewed-rpms/APPROVED
test -s /reviewed-rpms/SHA256SUMS
(cd /reviewed-rpms && sha256sum --strict -c SHA256SUMS)
# All community packages must be individually reviewed and signed.
test -s /reviewed-rpms/trusted-key.gpg
bash scripts/verify-runtime-inputs.sh /reviewed-rpms /reviewed-rpms/trusted-key.gpg
dnf -y --repofrompath=reviewed,file:///reviewed-rpms --setopt=reviewed.gpgcheck=1 --setopt=reviewed.gpgkey=file:///reviewed-rpms/trusted-key.gpg install hyprland-0.57.2-3.fc45.x86_64 quickshell-0.3.2-2.fc45.x86_64 xdg-desktop-portal-hyprland-1.5.0-3.fc45.x86_64 kitty grim python3 dbus-daemon mesa-dri-drivers qt6-qtwayland qt6-qtshadertools
# The locally built desktop RPM requires its own signature and reviewed source.
test -s /reviewed-rpms/lucasta-desktop-signed.rpm
test -s /reviewed-rpms/lucasta-build-key.gpg
rpm --import /reviewed-rpms/lucasta-build-key.gpg
rpmkeys --checksig /reviewed-rpms/lucasta-desktop-signed.rpm
dnf -y --setopt=localpkg_gpgcheck=1 install /reviewed-rpms/lucasta-desktop-signed.rpm
id genesis-test >/dev/null 2>&1 || useradd -m -s /bin/bash genesis-test
install -d -m 0700 -o genesis-test -g genesis-test /run/genesis-runtime /var/tmp/genesis-runtime-results
install -m 0755 scripts/desktop-runtime-probe.sh /usr/local/bin/genesis-desktop-probe
runuser -u genesis-test -- env HOME=/home/genesis-test XDG_RUNTIME_DIR=/run/genesis-runtime dbus-run-session -- timeout 180s /usr/local/bin/genesis-desktop-probe /var/tmp/genesis-runtime-results

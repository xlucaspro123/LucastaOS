#!/usr/bin/env bash
# Build a disposable Fedora diagnostic root and boot it with systemd.
# Run inside a Fedora container; no host disk devices are accessed.
set -euo pipefail
[[ $# == 1 ]] || { echo "Usage: $0 EMPTY_OUTPUT_DIR" >&2; exit 2; }
out=$(realpath "$1")
[[ -d "$out" && -z "$(ls -A "$out")" ]]
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
root="$work/root"
mkdir -p "$root"
dnf -y --use-host-config --releasever=45 --installroot="$root" --setopt=install_weak_deps=False install systemd systemd-udev bash coreutils kernel-core
image=$(find "$root/usr/lib/modules" -name vmlinuz -type f -print -quit)
test -f "$image"
cp "$image" "$out/vmlinuz"
# This is a RAM-only diagnostic initramfs, not an installation image.
mkdir -p "$root/etc/systemd/system/genesis-probe.target.wants"
rpm --root "$root" -q systemd systemd-udev kernel-core
rpm --root "$root" -qa | sort > "$out/packages.txt"
test -x "$root/usr/lib/systemd/systemd"
cat > "$root/etc/systemd/system/genesis-probe.target" <<'EOF'
[Unit]
Description=Genesis diagnostic boot
Requires=basic.target
After=basic.target
AllowIsolate=yes
EOF
cat > "$root/etc/systemd/system/genesis-probe.service" <<'EOF'
[Unit]
Description=Genesis systemd diagnostic
After=basic.target
[Service]
Type=oneshot
ExecStart=/usr/bin/bash -c 'echo LUCasta_GENESIS_SYSTEMD_OK; /usr/bin/systemctl --no-block poweroff'
StandardOutput=journal+console
StandardError=journal+console
EOF
ln -s ../genesis-probe.service "$root/etc/systemd/system/genesis-probe.target.wants/genesis-probe.service"
# Systemd must see an initramfs and an executable init.
touch "$root/etc/initrd-release"
ln -sfn usr/lib/systemd/systemd "$root/init"
# Kernel modules and package caches are unnecessary for the RAM-only probe.
rm -rf -- "$root/usr/lib/modules" "$root/var/cache/dnf" "$root/var/cache/libdnf5"
(cd "$root" && find . -xdev -print0 | cpio --null -o --format=newc --quiet | gzip -1n > "$out/initramfs.gz")
sha256sum "$out/vmlinuz" "$out/initramfs.gz"

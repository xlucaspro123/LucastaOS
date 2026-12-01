#!/usr/bin/env bash
# Boot a Fedora kernel with a tiny diagnostic initramfs. No host disk or network.
set -euo pipefail
[[ $# == 1 ]] || { echo "Usage: $0 KERNEL_IMAGE" >&2; exit 2; }
kernel=$(realpath "$1")
test -f "$kernel"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/root/bin"
busybox=$(command -v busybox)
cp "$busybox" "$work/root/bin/busybox"
cat > "$work/root/init" <<'EOF'
#!/bin/busybox sh
/bin/busybox echo LUCasta_GENESIS_KERNEL_BOOT_OK
/bin/busybox uname -a
/bin/busybox poweroff -f
EOF
chmod 755 "$work/root/init"
(cd "$work/root" && find . -print0 | cpio --null -o --format=newc --quiet | gzip -n > "$work/initramfs.gz")
set +e
timeout 180s qemu-system-x86_64 -machine q35,accel=tcg -cpu max -m 1024 -smp 2 -display none -monitor none -serial stdio -net none -no-reboot -kernel "$kernel" -initrd "$work/initramfs.gz" -append "console=ttyS0 rdinit=/init panic=1" >"$work/boot.log" 2>&1
rc=$?
set -e
tail -n 100 "$work/boot.log"
[[ "$rc" == 0 ]]
grep -Eq "^LUCasta_GENESIS_KERNEL_BOOT_OK[[:space:]]*$" "$work/boot.log"
if grep -Fq "Kernel panic" "$work/boot.log"; then exit 1; fi
echo 'Fedora kernel reached diagnostic userspace; no Lucasta desktop or ISO tested.'

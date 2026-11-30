#!/usr/bin/env bash
# Isolated firmware probe; no disk image, host disk, guest network or installer.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
qemu-system-x86_64 --version
if [[ -r /dev/kvm && -w /dev/kvm ]]; then echo "Host KVM accessible"; else echo "Host KVM unavailable; testing TCG"; fi
firmware=$(find /usr/share/OVMF -name 'OVMF_CODE_4M.fd' -print -quit)
vars=$(find /usr/share/OVMF -name 'OVMF_VARS_4M.fd' -print -quit)
test -f "$firmware"
test -f "$vars"
cp "$vars" "$work/vars.fd"
set +e
timeout 25s qemu-system-x86_64 -machine q35,accel=tcg -m 512 -smp 1 -display none -monitor none -serial "file:$work/serial.log" -net none -no-reboot -drive "if=pflash,format=raw,readonly=on,file=$firmware" -drive "if=pflash,format=raw,file=$work/vars.fd" >"$work/qemu.log" 2>&1
rc=$?
set -e
cat "$work/qemu.log"
cat "$work/serial.log"
[[ "$rc" == 124 ]]
grep -Eiq 'BdsDxe|UEFI|Boot Manager|Boot[0-9A-F]{4}|No bootable' "$work/serial.log"
echo 'UEFI firmware ran with software emulation; no operating system booted.'

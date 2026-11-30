#!/usr/bin/env bash
# Experimental BIOS-only diagnostic ISO. Not a live distribution or installer.
set -euo pipefail
[[ $# == 3 ]] || { echo "Usage: $0 KERNEL INITRAMFS OUTPUT_ISO" >&2; exit 2; }
kernel=$(realpath "$1"); initrd=$(realpath "$2"); output=$(realpath -m "$3")
test -f "$kernel"; test -f "$initrd"; test ! -e "$output"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/tree/boot/grub"
cp "$kernel" "$work/tree/boot/vmlinuz"
cp "$initrd" "$work/tree/boot/initramfs.gz"
cat > "$work/tree/boot/grub/grub.cfg" <<'EOF'
set timeout=0
set default=0
menuentry "Genesis diagnostic (RAM only)" {
  linux /boot/vmlinuz console=ttyS0 rdinit=/init panic=1
  initrd /boot/initramfs.gz
}
EOF
grub-mkrescue -o "$output" "$work/tree"
sha256sum "$output"

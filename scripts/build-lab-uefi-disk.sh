#!/usr/bin/env bash
# CI-only disk assembly. Uses regular files, no loop devices or mounted block devices.
set -euo pipefail
[[ $# == 2 ]]
root=$(realpath "$1")
out=$(realpath -m "$2")
[[ "$root" != / && -d "$root" && ! -e "$out" && ! -L "$out" ]]
test -s "$root/boot/genesis-vmlinuz"
test -s "$root/boot/genesis-initramfs.img"
mkdir -m 0700 "$out"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
# A self-contained EFI loader and an ext4 system volume. This is a diagnostic
# layout, not the proposed Btrfs production layout or an Anaconda installation.
disk="$out/genesis-lab.raw"
truncate -s 12G "$disk"
printf '%s\n' 'label: gpt' 'unit: sectors' '' 'start=2048, size=1228800, type=uefi' 'start=1230848, type=linux' | sfdisk --no-reread --no-tell-kernel "$disk"
sfdisk --json "$disk" > "$out/partition-table.json"
read -r efi_start efi_sectors root_start root_sectors < <(python3 -c 'import json,sys; t=json.load(open(sys.argv[1]))["partitiontable"]; assert t["sectorsize"]==512; a,b=t["partitions"]; print(a["start"],a["size"],b["start"],b["size"])' "$out/partition-table.json")
truncate -s "$((efi_sectors*512))" "$work/efi.img"
truncate -s "$((root_sectors*512))" "$work/root.img"
mkfs.fat -F 32 -n GENESIS_EFI "$work/efi.img"
uuid=$(cat /proc/sys/kernel/random/uuid)
mkfs.ext4 -q -F -U "$uuid" -L GENESIS_ROOT -d "$root" "$work/root.img"
mkdir -p "$work/efi/EFI/BOOT"
cat > "$work/grub.cfg" <<EOF
set timeout=0
search --no-floppy --file --set=root /EFI/BOOT/genesis-vmlinuz
linux /EFI/BOOT/genesis-vmlinuz root=UUID=$uuid rw console=ttyS0 genesis.test=macshell
initrd /EFI/BOOT/genesis-initramfs.img
boot
EOF
grub-mkstandalone --modules="part_gpt fat search search_fs_file linux normal" -O x86_64-efi -o "$work/efi/EFI/BOOT/BOOTX64.EFI" "boot/grub/grub.cfg=$work/grub.cfg"
mmd -i "$work/efi.img" ::/EFI ::/EFI/BOOT
mcopy -i "$work/efi.img" "$work/efi/EFI/BOOT/BOOTX64.EFI" ::/EFI/BOOT/BOOTX64.EFI
mcopy -i "$work/efi.img" "$root/boot/genesis-vmlinuz" ::/EFI/BOOT/genesis-vmlinuz
mcopy -i "$work/efi.img" "$root/boot/genesis-initramfs.img" ::/EFI/BOOT/genesis-initramfs.img
mdir -i "$work/efi.img" ::/EFI/BOOT
# Copy only into the newly created image, at validated sector offsets.
dd if="$work/efi.img" of="$disk" bs=1M oflag=seek_bytes seek="$((efi_start*512))" conv=notrunc,sparse status=none
dd if="$work/root.img" of="$disk" bs=1M oflag=seek_bytes seek="$((root_start*512))" conv=notrunc,sparse status=none
sfdisk --verify "$disk"
test "$(blkid -p -O "$((efi_start*512))" -S "$((efi_sectors*512))" -s TYPE -o value "$disk")" = vfat
test "$(blkid -p -O "$((root_start*512))" -S "$((root_sectors*512))" -s TYPE -o value "$disk")" = ext4
test "$(blkid -p -O "$((root_start*512))" -S "$((root_sectors*512))" -s UUID -o value "$disk")" = "$uuid"
echo GENESIS_LAB_DISK_ASSEMBLED

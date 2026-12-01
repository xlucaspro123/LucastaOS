#!/usr/bin/env bash
# Experimental optical boot of the already-tested Fedora desktop guest.
# Run on an isolated CI runner only. No physical disk target, no installer.
set -euo pipefail
[[ $# == 2 || $# == 3 ]] || { echo "Usage: $0 EXPORTED_GUEST_ROOT NEW_OUTPUT_DIR" >&2; exit 2; }
mode=${3:-diagnostic}
[[ "$mode" == diagnostic || "$mode" == interactive || "$mode" == interactive-test ]]
root=$(realpath "$1")
out=$(realpath -m "$2")
[[ "$root" != / && ! -e "$out" && ! -L "$out" ]]
test -s "$root/boot/genesis-vmlinuz"
test -s "$root/boot/genesis-initramfs.img"
mkdir -p "$out"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
mkdir -p "$work/tree/boot/grub"
cp "$root/boot/genesis-vmlinuz" "$work/tree/boot/vmlinuz"
# A dedicated initramfs mounts only the optical device and a volatile overlay.
# It intentionally never scans or mounts host hard disks.
modules=$(find "$root/usr/lib/modules" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | head -n1)
test -n "$modules"
mkdir -p "$work/init/bin" "$work/init/lib/modules" "$work/init/dev" "$work/init/proc" "$work/init/sys" "$work/init/run" "$work/init/newroot"
cp "$(command -v busybox)" "$work/init/bin/busybox"
for x in sh mount mkdir sleep modprobe switch_root cat echo umount; do ln -s busybox "$work/init/bin/$x"; done
# Copy the exact kernel module tree, including dependency indexes.
cp -a "$root/usr/lib/modules/$modules" "$work/init/lib/modules/"
cat > "$work/init/init" <<'INIT'
#!/bin/sh
export PATH=/bin
mount -t devtmpfs devtmpfs /dev
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t tmpfs tmpfs /run
# Prepare API mountpoints after devtmpfs hides the original /dev directory.
mkdir -p /dev/shm /dev/pts /sys/fs/cgroup
mount -t tmpfs -o mode=1777,nosuid,nodev tmpfs /dev/shm || exec sh
mount -t devpts -o mode=0620,gid=5 devpts /dev/pts || exec sh
mount -t cgroup2 -o nosuid,nodev,noexec cgroup2 /sys/fs/cgroup || exec sh
for m in ahci ata_piix sr_mod isofs squashfs overlay virtio_pci virtio_scsi; do modprobe "$m" || true; done
mkdir -p /run/optical /run/lower /run/upper /run/work
i=0
while [ ! -b /dev/sr0 ] && [ "$i" -lt 30 ]; do sleep 1; i=$((i+1)); done
mount -t iso9660 -o ro /dev/sr0 /run/optical || exec sh
mount -t squashfs -o ro,loop /run/optical/rootfs.squashfs /run/lower || exec sh
mount -t overlay overlay -o lowerdir=/run/lower,upperdir=/run/upper,workdir=/run/work /newroot || exec sh
echo GENESIS_API_FILESYSTEMS_READY
echo GENESIS_OPTICAL_ROOT_READY
mkdir -p /newroot/run /newroot/dev /newroot/proc /newroot/sys
for x in dev proc sys run; do mount --move /$x /newroot/$x || exec sh; done
exec switch_root /newroot /usr/lib/systemd/systemd
INIT
chmod 0755 "$work/init/init"
# BusyBox loop mounting needs the loop driver available.
sed -i 's/sr_mod isofs/sr_mod loop isofs/' "$work/init/init"
(cd "$work/init" && find . -print0 | cpio --null -o -H newc | gzip -1) > "$work/tree/boot/initramfs.gz"
# OCI exports do not guarantee Fedora SELinux labels. Fail closed for interactive
# images if the offline relabel cannot be applied and verified.
if [[ "$mode" != diagnostic ]]; then
  contexts="$root/etc/selinux/targeted/contexts/files/file_contexts"
  test -s "$contexts"
  setfiles -F -r "$root" "$contexts" "$root"
  getfattr -n security.selinux --only-values "$root/usr/lib/systemd/systemd" | grep -aFq ':init_exec_t:'
  echo GENESIS_SELINUX_ROOT_LABELS_READY
fi
mksquashfs "$root" "$work/tree/rootfs.squashfs" -noappend -comp zstd -processors 2 -e boot/genesis-initramfs.img tmp/candidates tmp/macshell tmp/local-rpm src .dockerenv run/.containerenv
cat > "$work/tree/boot/grub/grub.cfg" <<'GRUB'
set timeout=0
set default=0
menuentry "Lucasta OS Genesis - experimental optical diagnostic" {
  linux /boot/vmlinuz console=ttyS0 rdinit=/init genesis.test=macshell
  initrd /boot/initramfs.gz
}
GRUB
name=genesis-desktop-preview.iso
if [[ "$mode" == interactive || "$mode" == interactive-test ]]; then
  test -f "$root/etc/sddm.conf.d/90-genesis-live.conf"
  test ! -e "$root/etc/systemd/system/genesis-guest.service"
  sed -i 's/experimental optical diagnostic/interactive experimental preview/; s/ genesis.test=macshell//' "$work/tree/boot/grub/grub.cfg"
  name=genesis-interactive-preview.iso
  # Avoid inheriting container markers from the exported OCI root.
  if [[ "$mode" == interactive-test ]]; then
    sed -i 's/rdinit=\/init$/rdinit=\/init genesis.interactive_test=1/' "$work/tree/boot/grub/grub.cfg"
    name=genesis-interactive-test.iso
  fi
fi
grub-mkrescue -o "$out/$name" "$work/tree"
(cd "$out" && sha256sum "$name" > SHA256SUMS)
echo GENESIS_PREVIEW_ISO_CREATED

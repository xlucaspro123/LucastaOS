#!/usr/bin/env python3
"""Unprivileged filesystem smoke test using self-created regular files only."""
import pathlib
import subprocess
import tempfile

def run(*args):
    return subprocess.run(args, check=True, capture_output=True, text=True, timeout=60).stdout

def main():
    with tempfile.TemporaryDirectory(prefix="genesis-fs-") as temp:
        root = pathlib.Path(temp)
        for filename, size, formatter, expected in (
            ("efi.img", 600 * 1024**2, ["mkfs.fat", "-F", "32", "-n", "GENESIS_EFI"], "vfat"),
            ("boot.img", 1024**3, ["mkfs.ext4", "-L", "GENESIS_BOOT"], "ext4"),
            ("system.img", 2 * 1024**3, ["mkfs.btrfs", "-L", "GENESIS_SYSTEM"], "btrfs"),
        ):
            image = root / filename
            with image.open("xb") as f:
                f.truncate(size)
            assert image.is_file() and not image.is_symlink()
            run(*formatter, str(image))
            actual = run("blkid", "-p", "-s", "TYPE", "-o", "value", str(image)).strip()
            if actual != expected:
                raise RuntimeError(f"{filename}: expected {expected}, got {actual}")
            print(f"GENESIS_FILESYSTEM_OK {filename} {actual}")
        print("GENESIS_FILESYSTEM_LAB_OK")

if __name__ == "__main__":
    main()

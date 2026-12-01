#!/usr/bin/env python3
"""CI-only partition table test. Creates its own regular file; accepts no target."""
import json
import os
import pathlib
import stat
import subprocess
import tempfile

SECTOR = 512
MIB = 1024 * 1024

def main():
    with tempfile.TemporaryDirectory(prefix="genesis-partition-lab-") as directory:
        image = pathlib.Path(directory) / "synthetic.img"
        with image.open("xb") as file:
            file.truncate(64 * 1024**3)
        assert stat.S_ISREG(image.lstat().st_mode)
        # Fixed, synthetic GPT layout; no loop device, mount, sudo, or physical disk.
        sizes = [600 * MIB // SECTOR, 1024 * MIB // SECTOR, 48 * 1024**3 // SECTOR]
        start = 2048
        entries = []
        expected = []
        types = ["uefi", "linux", "linux"]
        for size, kind in zip(sizes, types):
            entries.append(f"start={start}, size={size}, type={kind}")
            expected.append((start, size))
            start += size
        recipe = "label: gpt\nunit: sectors\n\n" + "\n".join(entries) + "\n"
        subprocess.run(["sfdisk", "--no-reread", "--no-tell-kernel", str(image)],
                       input=recipe, text=True, check=True, capture_output=True, timeout=30)
        output = subprocess.run(["sfdisk", "--json", str(image)], check=True,
                                capture_output=True, text=True, timeout=30)
        table = json.loads(output.stdout)["partitiontable"]
        assert table["label"] == "gpt"
        assert table["sectorsize"] == SECTOR
        assert [(p["start"], p["size"]) for p in table["partitions"]] == expected
        assert start * SECTOR < image.stat().st_size
        print(json.dumps({"mode":"synthetic-image-only","table":table,"verified":True}, indent=2))
        print("GENESIS_VIRTUAL_PARTITION_TABLE_OK")

if __name__ == "__main__":
    main()

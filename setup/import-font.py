#!/usr/bin/env python3
"""Import a user-selected licensed font, without root or network access."""
import hashlib
import os
import stat
import subprocess
import sys
import tempfile
from pathlib import Path

def main():
    source = Path(sys.argv[1])
    if source.suffix.lower() not in (".ttf", ".otf"):
        raise ValueError("Only TTF and OTF are supported")
    with source.open("rb") as stream:
        info = os.fstat(stream.fileno())
        if not stat.S_ISREG(info.st_mode) or info.st_size > 32 * 1024 * 1024:
            raise ValueError("Invalid file or exceeds 32 MiB")
        data = stream.read(32 * 1024 * 1024 + 1)
    if len(data) > 32 * 1024 * 1024 or data[:4] not in (b"\x00\x01\x00\x00", b"OTTO", b"true"):
        raise ValueError("Invalid font header")
    root = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "fonts/lucasta-imported"
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=root, suffix=source.suffix.lower(), prefix=".import-", delete=False) as tmp:
        tmp.write(data)
        temp = Path(tmp.name)
    try:
        result = subprocess.run(["fc-scan", "--format", "%{family}\n", str(temp)], check=True, capture_output=True, text=True, timeout=15)
        family = result.stdout.strip().splitlines()[0].split(",")[0].strip()
        if not family or len(family) > 150 or any(ord(c) < 32 for c in family):
            raise ValueError("Invalid font family")
        dest = root / (hashlib.sha256(data).hexdigest() + source.suffix.lower())
        if not dest.exists():
            os.replace(temp, dest)
        subprocess.run(["fc-cache", "-f", str(root)], check=True, timeout=60, stdout=subprocess.DEVNULL)
        print(family)
    finally:
        temp.unlink(missing_ok=True)

if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, IndexError, subprocess.SubprocessError) as exc:
        print(str(exc), file=sys.stderr)
        sys.exit(1)

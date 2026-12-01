#!/usr/bin/env python3
"""Read or queue desktop appearance settings. Never edit live MacShell JSON."""
import json, os, re, sys, tempfile
from pathlib import Path

ROOT = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config") / "lucasta"
DEFAULT = dict(fontFamily="System", accent="#a855f7", appearance="dark")

def validate(value):
    family, accent, appearance = (value[k] for k in DEFAULT)
    if not isinstance(family, str) or not family or len(family) > 150 or any(ord(c) < 32 for c in family):
        raise ValueError("Invalid family")
    if not isinstance(accent, str) or not re.fullmatch(r"#[0-9a-fA-F]{6}", accent) or appearance not in ("dark", "light", "auto"):
        raise ValueError("Invalid appearance")
    return dict(fontFamily=family, accent=accent, appearance=appearance)

def read():
    for name in ("pending-appearance.json", "first-setup.json"):
        path = ROOT / name
        if path.exists():
            return validate(json.loads(path.read_text()))
    return DEFAULT.copy()

def queue(value):
    value = validate(value)
    ROOT.mkdir(parents=True, exist_ok=True)
    fd, name = tempfile.mkstemp(dir=ROOT)
    try:
        with os.fdopen(fd, "w") as stream:
            json.dump(value, stream)
        os.replace(name, ROOT / "pending-appearance.json")
    finally:
        Path(name).unlink(missing_ok=True)

if __name__ == "__main__":
    if len(sys.argv) == 1:
        print(json.dumps(read()))
    elif len(sys.argv) == 4:
        queue(dict(zip(DEFAULT, sys.argv[1:])))
    else:
        sys.exit(2)

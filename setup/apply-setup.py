#!/usr/bin/env python3
"""Save explicit first-run preferences; no privileged operations."""
import json, os, re, sys, tempfile
from pathlib import Path

def write_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.is_symlink():
        raise ValueError("Refusing symbolic link")
    fd, tmp = tempfile.mkstemp(dir=path.parent)
    try:
        with os.fdopen(fd, "w") as stream:
            json.dump(value, stream, ensure_ascii=False, indent=2)
            stream.write("\n")
        os.replace(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)

def main():
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    if sys.argv[1:] == ["--pending"]:
        value = json.loads((config / "lucasta/pending-appearance.json").read_text())
        family, accent, appearance = (value[k] for k in ("fontFamily", "accent", "appearance"))
    else:
        family, accent, appearance = sys.argv[1:]
    if not family or len(family) > 150 or any(ord(c) < 32 for c in family):
        raise ValueError("Invalid font")
    if not re.fullmatch(r"#[0-9a-fA-F]{6}", accent) or appearance not in ("dark", "light", "auto"):
        raise ValueError("Invalid appearance")
    config = Path(os.environ.get("XDG_CONFIG_HOME") or Path.home() / ".config")
    pending = []
    for component in ("macbar", "macdock"):
        path = config / component / "settings.json"
        if path.is_symlink():
            raise ValueError("Refusing symbolic link")
        value = json.loads(path.read_text()) if path.exists() else {}
        if not isinstance(value, dict):
            raise ValueError("Invalid settings")
        value.update(accent=accent, appearanceMode=appearance)
        # Use MacShell's original Liquid Glass styles on new profiles only.
        value.setdefault("dockStyle" if component == "macdock" else "barStyle", "liquid")
        if family == "System":
            value.pop("fontFamily", None)
        else:
            value["fontFamily"] = family
        if appearance != "auto":
            value["darkMode"] = appearance == "dark"
        pending.append((path, value))
    for path, value in pending:
        write_json(path, value)
    write_json(config / "lucasta" / "first-setup.json", dict(completed=True, fontFamily=family, accent=accent, appearance=appearance))

if __name__ == "__main__":
    main()

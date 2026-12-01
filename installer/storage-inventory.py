#!/usr/bin/env python3
"""Read-only storage inventory. Never mount, resize or write a block device."""
import json
import subprocess
import sys

def inventory():
    result = subprocess.run(
        ["lsblk", "--json", "--bytes", "--output",
         "NAME,PATH,TYPE,SIZE,FSTYPE,LABEL,MOUNTPOINTS,RO,RM,MODEL,TRAN"],
        check=True, capture_output=True, text=True, timeout=15,
    )
    data = json.loads(result.stdout)
    def normalize(node):
        return {
            "name": node.get("name"),
            "path": node.get("path"),
            "type": node.get("type"),
            "sizeBytes": int(node.get("size") or 0),
            "filesystem": node.get("fstype"),
            "label": node.get("label"),
            "mountedAt": [p for p in (node.get("mountpoints") or []) if p],
            "readOnly": bool(node.get("ro")),
            "removable": bool(node.get("rm")),
            "model": (node.get("model") or "").strip(),
            "transport": node.get("tran"),
            "children": [normalize(c) for c in node.get("children", [])],
        }
    return {"mode": "read-only", "installationEnabled": False,
            "disks": [normalize(d) for d in data["blockdevices"] if d.get("type") == "disk"]}

if __name__ == "__main__":
    try:
        print(json.dumps(inventory(), ensure_ascii=False))
    except (OSError, subprocess.SubprocessError, ValueError, KeyError) as exc:
        print(str(exc), file=sys.stderr)
        sys.exit(1)

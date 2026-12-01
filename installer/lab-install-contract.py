#!/usr/bin/env python3
"""Validate a synthetic lab install request. Does not perform installation."""
import json
import sys

def validate(request):
    if not isinstance(request, dict) or set(request) != {"mode", "target", "capacityGB", "firmware"}:
        raise ValueError("Invalid request schema")
    if request["mode"] != "simulation" or request["target"] != "disposable-virtual-disk":
        raise ValueError("Only synthetic lab targets are supported")
    if type(request["capacityGB"]) is not int or not 40 <= request["capacityGB"] <= 256:
        raise ValueError("Lab capacity must be 40–256 GB")
    if request["firmware"] not in ("uefi", "bios"):
        raise ValueError("Invalid firmware")
    return {"accepted": True, "installationEnabled": False, "operations": [],
            "target": request["target"], "capacityGB": request["capacityGB"],
            "firmware": request["firmware"], "backend": "anaconda-candidate"}

if __name__ == "__main__":
    try:
        print(json.dumps(validate(json.load(sys.stdin))))
    except (ValueError, TypeError) as exc:
        print(str(exc), file=sys.stderr)
        sys.exit(2)

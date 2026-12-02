#!/usr/bin/env python3
"""Summarize a Linux meminfo snapshot without changing the system."""
import argparse
import json
from pathlib import Path

def summarize(raw):
    values = {}
    for line in raw.splitlines():
        fields = line.split()
        if len(fields) == 3 and fields[2] == "kB":
            values[fields[0].rstrip(":")] = int(fields[1])
    total = values["MemTotal"]
    available = values["MemAvailable"]
    swap = values.get("SwapTotal", 0)
    free = values.get("SwapFree", 0)
    if not (total > 0 and 0 <= available <= total and 0 <= free <= swap):
        raise ValueError("Invalid memory counters")
    return {
        "totalMiB": round(total / 1024, 1),
        "availableMiB": round(available / 1024, 1),
        "usedEstimateMiB": round((total - available) / 1024, 1),
        "swapCapacityMiB": round(swap / 1024, 1),
        "swapUsedMiB": round((swap - free) / 1024, 1),
    }

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("snapshot", type=Path)
    args = parser.parse_args()
    print(json.dumps(summarize(args.snapshot.read_text()), indent=2))

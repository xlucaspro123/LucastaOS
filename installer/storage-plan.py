#!/usr/bin/env python3
"""Pure simulation: no device paths, subprocesses, filesystem or disk writes."""
import json
import sys

def plan(capacity, allocation, firmware):
    if type(capacity) is not int or type(allocation) is not int:
        raise ValueError("Se requieren cantidades enteras en GB.")
    if firmware not in ("uefi", "bios"):
        raise ValueError("Modo de arranque no reconocido.")
    if not 60 <= capacity <= 100000 or not 40 <= allocation <= capacity - 20:
        raise ValueError("El reparto debe reservar al menos 40 GB para el sistema y 20 GB restantes.")
    # Decimal GB for UI; illustrative sizes, not an executable partition table.
    total = allocation * 1000000000
    boot = 1000000000
    firmware_bytes = 600000000 if firmware == "uefi" else 2000000
    return {"mode": "simulation", "installationEnabled": False,
            "capacityGB": capacity, "allocationGB": allocation,
            "remainingGB": capacity - allocation, "firmware": firmware,
            "volumes": [
                {"name": "Arranque EFI" if firmware == "uefi" else "Arranque BIOS", "bytes": firmware_bytes},
                {"name": "Archivos de arranque", "bytes": boot},
                {"name": "Sistema y archivos personales", "bytes": total - boot - firmware_bytes}
            ], "operations": [], "warning": "No representa un disco real ni autoriza cambios."}

if __name__ == "__main__":
    try:
        if len(sys.argv) != 4:
            raise ValueError("Se requieren capacidad, asignación y modo de arranque.")
        print(json.dumps(plan(int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]), ensure_ascii=False))
    except ValueError as exc:
        print(str(exc), file=sys.stderr)
        sys.exit(2)

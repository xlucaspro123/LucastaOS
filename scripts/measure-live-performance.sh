#!/usr/bin/env bash
# Read-only diagnostics for live guest or physical hardware.
set -euo pipefail
export LC_ALL=C
printf '=== Genesis performance snapshot ===\n'
date -u
printf '\n=== Memory (KiB) ===\n'
grep -E '^(MemTotal|MemAvailable|SwapTotal|SwapFree|Dirty|Writeback):' /proc/meminfo
printf '\n=== Swap ===\n'
cat /proc/swaps
printf '\n=== Compressed swap ===\n'
if command -v zramctl >/dev/null; then zramctl --output NAME,ALGORITHM,DISKSIZE,DATA,COMPR,TOTAL; fi
printf '\n=== CPU, memory and I/O pressure ===\n'
for resource in cpu memory io; do
  if [[ -r /proc/pressure/$resource ]]; then printf '%s\n' "$resource"; cat "/proc/pressure/$resource"; fi
done
printf '\n=== Most memory-intensive processes ===\n'
ps -eo comm,rss,%cpu --sort=-rss | head -n 16 || true
printf '\n=== Storage types (read-only inventory) ===\n'
lsblk -d -o NAME,TYPE,SIZE,ROTA,TRAN
printf '\n=== Boot timing ===\n'
systemd-analyze time || true
printf '\n=== Failed services ===\n'
systemctl --failed --no-pager || true
printf '\n=== Security enforcement ===\n'
if command -v getenforce >/dev/null; then getenforce; fi

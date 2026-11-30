#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n scripts/doctor.sh
bash -n tests/check.sh
test -s VERSION
test -s packages/requirements.tsv
printf 'Static foundation checks passed. Runtime compatibility is not tested.\n'

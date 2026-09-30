#!/usr/bin/env bash
# Convenience wrapper for PLC/scripts/regen-symbols.py.
#
# Reads PLC/symbols/symbols.json and writes PLC/Ekran generated bindings.
set -euo pipefail
cd "$(dirname "$0")/.."
PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$PROJECT_ROOT"
exec python3 PLC/scripts/regen-symbols.py "$@"

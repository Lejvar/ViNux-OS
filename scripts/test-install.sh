#!/usr/bin/env bash
set -euo pipefail
export VINUX_VM_MODE="${VINUX_VM_MODE:-install}"
exec bash "$(dirname "$0")/test-vm.sh" "$@"

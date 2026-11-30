#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test -f archiso/profiledef.sh || { echo "Initialize the Archiso profile first."; exit 1; }
test -f archiso/pacman.local.conf && test -f archiso/syslinux/splash.png || {
    echo "Run bash scripts/configure-profile.sh before building." >&2
    exit 1
}
output="${1:-out}"
mkdir -p "$output/.build"
build_work="$(mktemp -d "$(realpath "$output")/.build/vinux-build.XXXXXXXX")"
mkarchiso -v -C "$PWD/archiso/pacman.local.conf" -w "$build_work" -o "$(realpath "$output")" "$PWD/archiso"

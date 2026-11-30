#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test -f archiso/profiledef.sh || { echo "Initialize the Archiso profile first."; exit 1; }
mkdir -p out
sudo mkarchiso -v -w "$PWD/work" -o "$PWD/out" "$PWD/archiso"

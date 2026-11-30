#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
test -f archiso/profiledef.sh || { echo "Initialize the Archiso profile first."; exit 1; }
mkdir -p out work
build_work="$(sudo mktemp -d "$PWD/work/build.XXXXXXXX")"
sudo mkarchiso -v -w "$build_work" -o "$PWD/out" "$PWD/archiso"

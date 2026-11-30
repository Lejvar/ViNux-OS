#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
iso="${1:-out/vinux-0.0.3-dev-x86_64.iso}"
test -f "$iso" || { echo "ISO not found: $iso"; exit 1; }
mkdir -p work/vm
disk=work/vm/install-test.qcow2
test -e "$disk" || qemu-img create -f qcow2 "$disk" 64G
qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 16384 -device virtio-vga -display none -spice addr=127.0.0.1,port=5930,disable-ticketing=on -device virtio-serial-pci -chardev spicevmc,id=vdagent,name=vdagent -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 -nic user,model=virtio-net-pci -audiodev spice,id=audio0 -device ich9-intel-hda -device hda-duplex,audiodev=audio0 -drive file="$disk",format=qcow2,if=virtio -cdrom "$iso" -boot order=c,once=d

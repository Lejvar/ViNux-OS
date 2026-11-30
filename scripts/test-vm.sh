#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
qemu-system-x86_64 -enable-kvm -cpu host -smp 4 -m 8192 -device virtio-vga -display none -spice addr=127.0.0.1,port=5930,disable-ticketing=on -device virtio-serial-pci -chardev spicevmc,id=vdagent,name=vdagent -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 -nic user,model=virtio-net-pci -cdrom out/vinux-0.0.3-dev-x86_64.iso -boot d

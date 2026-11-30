#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

iso="${1:-out/vinux-0.0.4-dev-x86_64.iso}"
mode="${VINUX_VM_MODE:-live}"
firmware_mode="${VINUX_VM_FIRMWARE:-bios}"
if [[ "$mode" != installed && ! -f "$iso" ]]; then
    echo "ISO not found: $iso" >&2
    exit 1
fi

if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    accelerator=(-accel kvm -cpu host)
else
    accelerator=(-accel tcg -cpu max)
fi

firmware=()
case "$firmware_mode" in
    bios) ;;
    uefi)
        ovmf="${VINUX_OVMF_DIR:-/usr/share/edk2/x64}"
        test -r "$ovmf/OVMF_CODE.4m.fd" && test -r "$ovmf/OVMF_VARS.4m.fd" ||
            { echo "Install edk2-ovmf or set VINUX_OVMF_DIR." >&2; exit 1; }
        mkdir -p vm
        vars=$(mktemp vm/ovmf-vars.XXXXXXXX)
        trap 'rm -f -- "$vars"' EXIT
        cp "$ovmf/OVMF_VARS.4m.fd" "$vars"
        firmware=(-drive "if=pflash,format=raw,readonly=on,file=$ovmf/OVMF_CODE.4m.fd"
                  -drive "if=pflash,format=raw,file=$vars")
        ;;
    *) echo "VINUX_VM_FIRMWARE must be bios or uefi." >&2; exit 1 ;;
esac

storage=()
boot=(-cdrom "$iso" -boot d)
case "$mode" in
    live) ;;
    install|installed)
        mkdir -p vm
        disk="vm/install-test-$firmware_mode.qcow2"
        if [[ "$mode" == install && ! -e "$disk" && ! -L "$disk" ]]; then
            qemu-img create -f qcow2 "$disk" 64G
        fi
        [[ -f "$disk" && ! -L "$disk" ]] ||
            { echo "Expected a regular qcow2 file at $disk." >&2; exit 1; }
        disk_info=$(qemu-img info --output=json -f qcow2 "$disk")
        python3 -c 'import json, sys
info = json.load(sys.stdin)
if "backing-filename" in info or info.get("format-specific", {}).get("data", {}).get("data-file"):
    sys.exit("Expected a standalone qcow2 image without external files.")
' <<<"$disk_info"
        storage=(-drive "file=$disk,format=qcow2,if=virtio")
        if [[ "$mode" == installed ]]; then
            boot=(-boot c)
        else
            boot=(-cdrom "$iso" -boot order=c,once=d)
        fi
        ;;
    *) echo "VINUX_VM_MODE must be live, install or installed." >&2; exit 1 ;;
esac

network=(-nic user,model=virtio-net-pci)
if [[ "${VINUX_VM_OFFLINE:-0}" == 1 ]]; then
    network=(-nic none)
fi

qemu-system-x86_64 "${accelerator[@]}" -smp "${VINUX_VM_CPUS:-4}" -m "${VINUX_VM_RAM:-8192}" \
    "${firmware[@]}" -device virtio-vga -display none \
    -spice "addr=127.0.0.1,port=${VINUX_VM_PORT:-5930},disable-ticketing=on" \
    -device virtio-serial-pci -chardev spicevmc,id=vdagent,name=vdagent \
    -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
    "${network[@]}" -audiodev spice,id=audio0 \
    -device ich9-intel-hda -device hda-duplex,audiodev=audio0 \
    "${storage[@]}" "${boot[@]}"

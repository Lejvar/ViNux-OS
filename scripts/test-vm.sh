#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

iso="${1:-out/vinux-0.0.5-dev-x86_64.iso}"
mode="${VINUX_VM_MODE:-live}"
firmware_mode="${VINUX_VM_FIRMWARE:-bios}"
state_dir="${VINUX_VM_STATE_DIR:-vm}"
width="${VINUX_VM_WIDTH:-1280}"
height="${VINUX_VM_HEIGHT:-800}"
if [[ ! "$width" =~ ^[0-9]+$ || ! "$height" =~ ^[0-9]+$ ]]; then
    echo "VINUX_VM_WIDTH and VINUX_VM_HEIGHT must be pixel counts." >&2
    exit 1
fi
if [[ "$state_dir" == *,* ]]; then
    echo "VINUX_VM_STATE_DIR must be a path without commas." >&2
    exit 1
fi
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
        mkdir -p "$state_dir"
        vars=$(mktemp "$state_dir/ovmf-vars.XXXXXXXX")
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
        mkdir -p "$state_dir"
        disk="$state_dir/install-test-$firmware_mode.qcow2"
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

monitor=()
if [[ "${VINUX_VM_QMP:-}" == stdio ]]; then
    monitor=(-qmp stdio)
elif [[ -n "${VINUX_VM_QMP:-}" ]]; then
    monitor=(-qmp "unix:$VINUX_VM_QMP,server=on,wait=off")
fi
if [[ -n "${VINUX_VM_SERIAL_LOG:-}" ]]; then
    monitor+=(-serial "file:$VINUX_VM_SERIAL_LOG")
fi

display=(-spice "addr=127.0.0.1,port=${VINUX_VM_PORT:-5930},disable-ticketing=on"
         -device virtio-serial-pci -chardev spicevmc,id=vdagent,name=vdagent
         -device virtserialport,chardev=vdagent,name=com.redhat.spice.0)
audio=(-audiodev spice,id=audio0)
if [[ "${VINUX_VM_HEADLESS:-0}" == 1 ]]; then
    display=()
    audio=(-audiodev none,id=audio0)
fi
audio_codec=hda-duplex
if [[ -n "${VINUX_VM_AUDIO_LOG:-}" ]]; then
    audio=(-audiodev "wav,id=audio0,path=$VINUX_VM_AUDIO_LOG")
    audio_codec=hda-output
fi

qemu-system-x86_64 "${monitor[@]}" "${accelerator[@]}" -smp "${VINUX_VM_CPUS:-4}" -m "${VINUX_VM_RAM:-8192}" \
    "${firmware[@]}" -device "virtio-vga,xres=$width,yres=$height" -device virtio-tablet-pci -display none \
    "${display[@]}" "${network[@]}" "${audio[@]}" \
    -device ich9-intel-hda -device "$audio_codec,audiodev=audio0" \
    "${storage[@]}" "${boot[@]}"

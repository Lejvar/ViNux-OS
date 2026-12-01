# Build and VM testing

On an Arch-based x86-64 host with Archiso and its user namespace helpers,
prepare the [local Calamares repository](../packages/README.md) and install
ImageMagick. Run these commands from the repository root. The configure
script generates the host-local pacman configuration and the BIOS splash.

```sh
bash scripts/configure-profile.sh
bash build.sh out/installer-validation
```

Archiso uses a fresh work directory under `.build` inside the output
directory. Allow about 10 GiB of free space per build. The output directory
is optional and defaults to `out`.

## QEMU

```sh
bash scripts/test-vm.sh out/installer-validation/vinux-0.0.5-dev-x86_64.iso
```

For an install test, run the following command and open
`spice://127.0.0.1:5930` in a SPICE viewer. Select the guest's 64 GiB
VirtIO disk in Calamares. The launcher uses `vm/install-test-bios.qcow2`
and creates it on the first run.

```sh
bash scripts/test-install.sh out/installer-validation/vinux-0.0.5-dev-x86_64.iso
```

For UEFI, install `edk2-ovmf` and prefix the command with
`VINUX_VM_FIRMWARE=uefi`. This uses `vm/install-test-uefi.qcow2` and
a fresh writable copy of the firmware variables. The GRUB EFI fallback
path allows a separate installed-only boot with fresh firmware variables.

After installation, close the VM and run
`VINUX_VM_MODE=installed bash scripts/test-install.sh` with the same
firmware setting. This starts the guest from its virtual disk with the
ISO detached. To repeat with a blank disk, move the previous qcow2 test
image out of the way while QEMU is stopped.

Set `VINUX_VM_OFFLINE=1` to run with the guest network adapter disconnected.

The launcher selects KVM when available and otherwise uses QEMU software
emulation. `VINUX_VM_CPUS`, `VINUX_VM_RAM` (MiB), and `VINUX_VM_PORT`
override the defaults of four CPUs, 8192 MiB and TCP port 5930.
Use `VINUX_VM_WIDTH` and `VINUX_VM_HEIGHT` to set the initial display size.

For headless regression runs, set `VINUX_VM_STATE_DIR` to a new directory
for disposable disks and firmware variables. Set `VINUX_VM_HEADLESS=1` to
disable SPICE. Set `VINUX_VM_QMP` to a private Unix socket path or `stdio`
for input and screenshots. Set `VINUX_VM_SERIAL_LOG` to capture serial
output and `VINUX_VM_AUDIO_LOG` to record playback as WAV.
Append `console=ttyS0,115200` to the guest kernel command line to capture
kernel messages on the serial console.

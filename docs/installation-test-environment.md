# Installation test environment

Tested with ViNux 0.0.3-dev using scripts/test-install.sh.

- 64 GiB virtual disk detected as vda: passed.
- Virtual HDA audio playback: passed (reported by project owner).
- BIOS boot: passed.
- Calamares integration, UEFI boot and installed-system boot: pending.
- Physical hardware compatibility remains untested.

The 0.0.4-dev launcher now supports separate BIOS and UEFI qcow2 images.
See the [current procedure](../scripts/README.md) and
[0.0.4-dev test report](boot-test-0.0.4.md).

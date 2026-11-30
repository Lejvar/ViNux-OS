# Calamares installer

ViNux OS 0.0.4-dev uses Calamares to copy the live filesystem to the target,
configure the selected locale, keyboard and user, generate an installed-system
initramfs, and install GRUB. The configuration lives in
[`archiso/airootfs/etc/calamares`](../archiso/airootfs/etc/calamares/).

The validation target is an offline erase-disk install on a disposable virtual
disk with an ext4 root filesystem. UEFI uses a FAT32 EFI system partition at
`/boot/efi`. The preview disables manual partitioning and automatic LUKS.

See the [QEMU procedure](../scripts/README.md) and
[0.0.4-dev test report](../docs/boot-test-0.0.4.md).

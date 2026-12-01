# Calamares installer

ViNux OS 0.0.5-dev uses Calamares to copy the live filesystem to the target,
configure the selected locale, keyboard and user, generate an installed-system
initramfs, and install GRUB. The configuration lives in
[`archiso/airootfs/etc/calamares`](../archiso/airootfs/etc/calamares/).

The validation target is an offline erase-disk install on a disposable virtual
disk with an ext4 root filesystem. UEFI uses a FAT32 EFI system partition at
`/boot/efi`. The installer starts without a partitioning choice and
requires confirmation after the summary. It offers manual partitioning,
no swap, a small swap partition, or a swap file. ext4 remains the default
for automatic installation. Automatic LUKS and LVM controls are disabled.

See the [QEMU procedure](../scripts/README.md) and
[0.0.5-dev test report](../docs/boot-test-0.0.5.md).

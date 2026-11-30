# ViNux OS 0.0.4-dev installation validation

## Changes

Calamares now runs an offline installation sequence after the summary page.
It copies the pristine SquashFS and matching Linux kernel, removes live-session
autologin and installer authorization from the target, generates the target
initramfs, and runs GRUB installation. ViNux branding replaces the Calamares
placeholder. QEMU exposed missing slideshow and style keys during launcher
testing. The tested ISO includes both. Keyring initialization no longer
requires an NTP response, so the live system starts with the network
adapter disconnected.

## Build

The tested local ISO is `out/installer-validation/vinux-0.0.4-dev-x86_64.iso`
(2.3 GiB). The adjacent `.sha256` file records the image checksum.
Archiso completed with Zstandard SquashFS compression and reported that it
skipped several POSIX ACL attributes. Xorriso reported both BIOS and UEFI
El Torito entries. The SquashFS checksum and packaged Calamares
configuration matched the build inputs. The repository preparation changes
that keep local package artifacts out of Git were reviewed separately from
this ISO build.

## Results

| Check | Result |
| --- | --- |
| Previous preview, BIOS with the guest network disconnected | Reproduced an indefinite wait for kernel time synchronization after the live root mounted. |
| Bash syntax and Calamares configuration | Passed. Local YAML, branding assets, module names and unpack entries were checked against Calamares 3.4.2-2. |
| Offline live boot | Passed in BIOS and UEFI. Both guests reached the Plasma desktop. |
| Calamares launcher and wizard | Passed in both firmware modes. The ViNux-branded installer opened from Plasma and reached the partition summary with the 64 GiB VirtIO disk. |
| BIOS installation | Passed. Calamares created an MBR partition table and ext4 root on the virtual disk, completed the install, and the guest booted from that disk with the ISO detached. |
| UEFI installation | Passed. Calamares created GPT, a 1 GiB FAT32 EFI partition at `/boot/efi`, and an ext4 root. The guest booted from that disk with the ISO detached and fresh OVMF variables. |
| Installed account and desktop | Passed. Both guests displayed the SDDM login screen and accepted the password for the account created in Calamares. Both reached the Plasma desktop. |
| QEMU launcher | Verified BIOS and UEFI drive arguments, software emulation fallback, ISO detachment for installed-only boot, and rejection of a qcow2 image with a backing file. |

The tests used QEMU 11.1.3. Initial checks used TCG in the sandbox, and the
installer validation used KVM with two vCPUs and 4096 MiB RAM per guest.
The install test disks are standalone 64 GiB qcow2 files. The guests have
no host block device attached. Both installations ran with the guest
network adapter disconnected and used the automatic ext4 layout without
swap. Screenshots of the wizard, partition summaries, completion, login and
installed desktops are in `out/installer-validation/`.

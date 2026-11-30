# Changelog

## Unreleased

- Established project documentation and repository structure.
- Added preliminary branding and development roadmap.

## 0.0.4-dev

- Added the Calamares execution sequence for offline filesystem extraction,
  account setup, initramfs generation and BIOS or UEFI GRUB installation.
- Added ViNux installer branding and removed live-session autologin and
  installer authorization from the installed target.
- Switched the live SquashFS to Zstandard with four compression workers to
  reduce build resource use.
- Removed the live boot dependency on an NTP response for offline installs.
- Added BIOS and UEFI QEMU install launchers with separate qcow2 images,
  software emulation fallback and installed-only boot.

## 0.0.2-dev (pending testing)

- Added ViNux wallpaper, dark Plasma defaults and blue accent.
- Retained the default bottom panel.
- Isolated build work directories to prevent stale image reuse.

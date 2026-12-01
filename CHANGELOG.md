# Changelog

## Unreleased

- Established project documentation and repository structure.
- Added preliminary branding and development roadmap.

## 0.0.5-dev

- Added dark Calamares, SDDM and Plymouth branding, with palette-aware
  partition labels and a compact SDDM layout.
- Replaced the Welcome web page with a Qt application that reports detected
  PCI graphics devices and their bound kernel drivers.
- Added matching 32-bit and 64-bit Mesa Vulkan drivers, Vulkan diagnostics,
  and 32-bit GameMode and MangoHud components.
- Enabled explicit manual partitioning and a small swap partition option
  while retaining the summary and confirmation before installation.
- Added QMP and serial log options for headless QEMU validation.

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

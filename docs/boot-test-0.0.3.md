# ViNux OS 0.0.3-dev test report

Project owner reports successful VM boot.

## Passed
- Automatic custom wallpaper
- Dark theme and blue accent
- ViNux boot logo
- Custom start menu icon
- Welcome HTML page opens in browser as designed

- Steam launches successfully with 16 GiB VM RAM and cow_spacesize=10G.

## Partial
- SPICE clipboard works host to guest, not guest to host.

## Pending fixes
- Default writable storage was 256 MiB and nearly full; 4G allowed the initial update but filled up; 10G allowed Steam to launch.
- en_US.UTF-8 locale missing.
- Live user lacks sudo privileges.
- No audio device detected; QEMU launcher lacks virtual sound hardware.

Game execution, physical hardware and installation remain unverified.

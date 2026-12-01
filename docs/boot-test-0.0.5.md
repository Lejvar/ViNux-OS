# ViNux OS 0.0.5-dev validation

The regression image and VM artifacts are under `out/0.0.5-regression/`.
Test storage uses standalone disposable qcow2 images. The existing ISO
builds and test disks are kept in their original locations.

## Graphics and gaming

KDE uses the kernel's normal DRM driver binding and Mesa's device selection.
The Welcome application lists PCI display and 3D controllers, distinguishes
virtual adapters, and flags multiple physical graphics devices. Run
`python /usr/share/vinux/graphics.py` for JSON output and
`vulkaninfo --summary` to see which devices expose Vulkan.

| Hardware | Included Vulkan path | Compatibility |
| --- | --- | --- |
| AMD | RADV | Requires compatible GCN or RDNA hardware bound to `amdgpu`. |
| Intel | ANV | Requires a Mesa-supported Intel GPU with a working kernel graphics driver. |
| NVIDIA | NVK | Requires an NVK-supported device and a compatible Nouveau kernel and firmware path. |
| Hybrid | Mesa PRIME | Mesa can select a secondary GPU with `DRI_PRIME=1`. Verify the resulting device with `vulkaninfo`. |
| Virtual | Venus and lavapipe | Venus requires a compatible VirtIO Vulkan host backend. Lavapipe provides a software fallback. |

Each path includes its corresponding `lib32` ICD and uses Arch multilib's
32-bit loader. The official repositories also provide `nvidia-open`,
`nvidia-utils`, and `lib32-nvidia-utils`. The open NVIDIA module requires
Turing or newer hardware and matching NVIDIA userspace. The ISO keeps the
Mesa baseline and has no automatic vendor-package installation or global
driver overrides. Package resolution does not establish hardware support.
[Arch Vulkan packages](https://archlinux.org/packages/multilib/x86_64/lib32-vulkan-icd-loader/)
[Arch NVIDIA module](https://archlinux.org/packages/extra/x86_64/nvidia-open/)
[Arch 32-bit NVIDIA userspace](https://archlinux.org/packages/multilib/x86_64/lib32-nvidia-utils/)
[Mesa RADV](https://docs.mesa3d.org/drivers/radv.html)
[Mesa NVK](https://docs.mesa3d.org/drivers/nvk.html)

Steam, GameMode, and MangoHud are included. Use
`gamemoderun mangohud %command%` in an individual game's Steam launch options
to request temporary GameMode tuning and display the overlay. Desktop power
management stays at the system defaults outside a GameMode session.

## Results

Synthetic PCI fixtures passed for AMD, Intel, NVIDIA, VirtIO, a mixed
physical and virtual setup, and hybrid classification. An offscreen launch
of the native Welcome window stayed open until the test timeout. These checks
exercise enumeration and startup. Physical GPU compatibility and performance
remain untested.

### QEMU regression

QEMU 11.1.3 ran headless with KVM, VirtIO display and storage, three vCPUs
and 4 GiB RAM per guest. Calamares ran offline. Installed boots used
QEMU user-mode networking and the ISO was detached. UEFI booted with
fresh OVMF variables. The QMP and firmware logs and screenshots are in
the firmware subdirectories of `out/0.0.5-regression/` and
`out/0.0.5-regression/final/`.

| Check | BIOS | UEFI |
| --- | --- | --- |
| Live boot and desktop | Passed | Passed |
| Live Plymouth | Animation captured | Animation captured |
| Partitioning and confirmation | No default choice, manual editor opened, erase summary showed ext4 and 6.4 GiB swap | No default choice, erase summary showed GPT, a 1 GiB FAT32 ESP and ext4 |
| Calamares 3.4.2-3 | Completed; partition labels readable | Completed; partition labels readable |
| Independent boot | Passed from the VirtIO disk | Passed from the VirtIO disk with fresh OVMF variables |
| Installed Plymouth | Animation captured at 800×480 | Animation captured at 1280×800 |
| SDDM and Plasma | Compact layout, dark power controls, invalid password rejected, valid password entered Plasma | Standard layout, invalid password rejected, valid password entered Plasma |
| Networking | VirtIO Ethernet connected; HTTPS returned HTTP 200 | VirtIO Ethernet connected; HTTPS returned HTTP 200 |
| Audio | PipeWire stereo test captured to WAV | PipeWire stereo test captured to WAV |
| Native Welcome and graphics | Opened from Plasma and detected VirtIO; lavapipe enumerated; 32-bit Vulkan loader present | Opened from Plasma and detected VirtIO; lavapipe enumerated; 32-bit Vulkan loader present |
| GameMode | Active for the test process and inactive after exit | Active for the test process and inactive after exit |
| Steam | Launched from Welcome, updated and reached sign-in | Launched from Welcome, updated and reached sign-in |

The first run revealed that the greeter focused the password field while
typing the username. The updated image passed full username entry and
authentication from an empty greeter. A sandboxed TCG attempt reached SDDM
but displayed a black framebuffer after Plasma launched. The KVM runs
provided graphical regression results.

The full installation regression image is
`out/0.0.5-regression/final/vinux-0.0.5-dev-x86_64-install-regression.iso`.
The final local ISO in the same directory applies the last slideshow
layout adjustment. Its QML rendered through the packaged Calamares
slideshow module with all four corners at `#101217`. Archiso built the
final ISO, Xorriso confirmed both El Torito entries, and the final
SquashFS matched the updated slideshow, SDDM theme and Welcome source.
The adjacent SHA-256 file records the final ISO checksum.

The stereo recordings contained nonzero samples on both channels. On UEFI,
MangoHud drew its Vulkan overlay over `vkcube` using lavapipe. Hardware
telemetry was unavailable in the VM.

The Steam checks ended at the sign-in screen. Steam account sign-in, Proton
gameplay, physical GPUs and GPU switching, and hardware performance remain
untested. The QEMU tests used software Vulkan. Manual partitioning was opened
for inspection and automated partitioning was used for the installations.

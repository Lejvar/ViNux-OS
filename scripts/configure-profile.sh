#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
p=archiso
test -f "$p/profiledef.sh" || { echo "Copy the Archiso releng template first."; exit 1; }
python3 - <<'PY'
from pathlib import Path
import re
p=Path("archiso")
f=p/"profiledef.sh"
s=f.read_text()
for key,value in {"iso_name":"vinux","iso_label":"VINUX_004","iso_publisher":"ViNux OS","iso_application":"ViNux OS Live","iso_version":"0.0.4-dev"}.items():
    s=re.sub(r"^"+key+r"=.*$",lambda m:key+'="'+value+'"',s,flags=re.M)
f.write_text(s)
f=p/"packages.x86_64"
packages=set(f.read_text().splitlines())
packages.update("calamares grub efibootmgr squashfs-tools python-yaml sudo polkit-kde-agent steam gamemode mangohud vulkan-icd-loader lib32-vulkan-icd-loader lib32-mesa lib32-vulkan-radeon lib32-vulkan-intel spice-vdagent qt6-tools".split())
conf=p/"pacman.conf"
conf.write_text(conf.read_text().replace("#[multilib]\n#Include = /etc/pacman.d/mirrorlist","[multilib]\nInclude = /etc/pacman.d/mirrorlist"))
repo = Path("packages/local").resolve()
if not (repo / "vinux.db").exists():
    raise SystemExit("Build the local ViNux package repository first.")
c = conf.read_text()
c = re.sub(r"(?m)^\[vinux\]\n[^\[]*", "", c)
conf.write_text(c.rstrip()+"\n\n[vinux]\nSigLevel = Optional TrustAll\nServer = "+repo.as_uri()+"\n")
packages.update("breeze breeze-icons plasma-desktop plasma-workspace kwin sddm dolphin konsole firefox networkmanager plasma-nm pipewire pipewire-alsa pipewire-pulse wireplumber plasma-pa mesa vulkan-radeon vulkan-intel xorg-xwayland noto-fonts xdg-desktop-portal-kde kscreen".split())
f.write_text("\n".join(sorted(packages))+"\n")
root=p/"airootfs"
def write(name,data):
    f=root/name
    f.parent.mkdir(parents=True,exist_ok=True)
    f.write_text(data)
write("etc/calamares/settings.conf", """---
modules-search: [ local ]
instances:
- id: cleanup
  module: shellprocess
  config: shellprocess-cleanup.conf
sequence:
- show:
  - welcome
  - locale
  - keyboard
  - partition
  - users
  - summary
- exec:
  - partition
  - mount
  - unpackfs
  - shellprocess@cleanup
  - machineid
  - fstab
  - locale
  - keyboard
  - localecfg
  - users
  - initcpio
  - grubcfg
  - bootloader
  - umount
- show:
  - finished
branding: default
prompt-install: true
dont-chroot: false
oem-setup: false
""")
write("etc/calamares/modules/partition.conf", """---
efiSystemPartition: "/boot/efi"
efiSystemPartitionSize: 1024M
userSwapChoices: [none, file]
initialSwapChoice: none
initialPartitioningChoice: none
allowManualPartitioning: false
allowEncryption: false
defaultFileSystemType: ext4
availableFileSystemTypes: [ext4]
""")
write("etc/calamares/modules/users.conf", """---
defaultGroups: [users, wheel]
sudoersGroup: wheel
sudoersConfigureWithGroup: true
doAutologin: false
setRootPassword: true
doReusePassword: true
userShell: /bin/bash
passwordRequirements:
  nonempty: true
""")
write("etc/calamares/modules/unpackfs.conf", """unpack:
- source: /run/archiso/bootmnt/arch/x86_64/airootfs.sfs
  sourcefs: squashfs
  destination: ""
- source: /run/archiso/bootmnt/arch/boot/x86_64/vmlinuz-linux
  sourcefs: file
  destination: /boot/vmlinuz-linux
""")
write("etc/calamares/modules/initcpio.conf", "kernel: linux\nbe_unsafe: false\n")
write("etc/calamares/modules/shellprocess-cleanup.conf", """dontChroot: false
timeout: 120
script:
- /bin/bash /usr/local/bin/vinux-installed-cleanup
""")
write("usr/local/bin/vinux-installed-cleanup", """#!/bin/bash
set -eu
rm -f /etc/systemd/system/graphical.target.wants/vinux-live-user.service /etc/systemd/system/vinux-live-user.service /etc/sddm.conf.d/10-vinux.conf /etc/systemd/system/getty@tty1.service.d/autologin.conf
rm -f /etc/systemd/system/multi-user.target.wants/pacman-init.service /etc/systemd/system/multi-user.target.wants/livecd-talk.service /etc/systemd/system/sound.target.wants/livecd-alsa-unmuter.service /etc/systemd/system/etc-pacman.d-gnupg.mount
rm -f /etc/systemd/system/cloud-init.target.wants/*.service /etc/systemd/system-generators/systemd-gpt-auto-generator
rm -f /etc/mkinitcpio.conf.d/archiso.conf /etc/systemd/journald.conf.d/volatile-storage.conf /etc/systemd/logind.conf.d/do-not-suspend.conf /etc/ssh/sshd_config.d/10-archiso.conf
if id vinux >/dev/null 2>&1; then userdel -r vinux; fi
passwd -l root
mkdir -p /etc/mkinitcpio.d /boot
cat > /etc/mkinitcpio.conf <<'EOF'
MODULES=()
BINARIES=()
FILES=()
HOOKS=(base udev autodetect modconf kms keyboard keymap block filesystems fsck)
COMPRESSION="zstd"
EOF
cat > /etc/mkinitcpio.d/linux.preset <<'EOF'
ALL_config="/etc/mkinitcpio.conf"
ALL_kver="/boot/vmlinuz-linux"
PRESETS=('default' 'fallback')
default_image="/boot/initramfs-linux.img"
fallback_image="/boot/initramfs-linux-fallback.img"
fallback_options="-S autodetect"
EOF
""")
write("etc/calamares/modules/bootloader.conf", """efiBootLoader: grub
efiBootloaderId: ViNux
grubInstall: grub-install
grubMkconfig: grub-mkconfig
grubCfg: /boot/grub/grub.cfg
grubProbe: grub-probe
efiBootMgr: efibootmgr
""")
# Reuse the compiled package's branding layout, replacing placeholder identity.
import shutil
brand_source=Path("packages/aur/calamares/pkg/calamares/usr/share/calamares/branding/default")
if brand_source.is_dir():
    dest=root/"etc/calamares/branding/vinux"
    shutil.copytree(brand_source,dest,dirs_exist_ok=True)
    desc=dest/"branding.desc"
    if desc.exists():
        t=desc.read_text()
        t=re.sub(r'(?m)^(\s*componentName:).*$',r'\1 vinux',t)
        for key,val in {"productName":"ViNux OS","shortProductName":"ViNux","version":"0.0.4-dev","shortVersion":"0.0.4","versionedName":"ViNux OS 0.0.4-dev","shortVersionedName":"ViNux 0.0.4","bootloaderEntryName":"ViNux OS"}.items():
            t=re.sub(r"(?m)^(\\s*"+key+r":).*$",lambda m:m.group(1)+" "+val,t)
        desc.write_text(t)
        settings=root/"etc/calamares/settings.conf"
        settings.write_text(settings.read_text().replace("branding: default","branding: vinux"))
write("etc/hostname","vinux\n")
write("etc/motd","Welcome to ViNux OS 0.0.4-dev\n")
write("etc/os-release",'NAME="ViNux OS"\nPRETTY_NAME="ViNux OS 0.0.4-dev"\nID=vinux\nID_LIKE=arch\nVERSION_ID=0.0.4-dev\n')
write("etc/systemd/system/vinux-live-user.service","[Unit]\nDescription=Prepare ViNux live desktop user\nBefore=sddm.service\n[Service]\nType=oneshot\nExecStart=/usr/bin/bash -c 'id vinux >/dev/null 2>&1 || useradd -m -s /bin/bash vinux'\nExecStart=/usr/bin/passwd -d vinux\nRemainAfterExit=yes\n[Install]\nWantedBy=graphical.target\n")
write("etc/sddm.conf.d/10-vinux.conf","[Autologin]\nUser=vinux\nSession=plasma.desktop\nRelogin=false\n")
system=root/"etc/systemd/system"
for link in system.rglob("*"):
    if link.is_symlink() and link.name in {"systemd-networkd.service","systemd-networkd.socket","iwd.service","sshd.service","choose-mirror.service","systemd-networkd-wait-online.service"}:
        link.unlink()
def link(name,target):
    f=system/name
    f.parent.mkdir(parents=True,exist_ok=True)
    if f.is_symlink(): f.unlink()
    elif f.exists(): raise RuntimeError(f"Unexpected existing file: {f}")
    f.symlink_to(target)
link("default.target","/usr/lib/systemd/system/graphical.target")
link("display-manager.service","/usr/lib/systemd/system/sddm.service")
link("multi-user.target.wants/NetworkManager.service","/usr/lib/systemd/system/NetworkManager.service")
link("graphical.target.wants/vinux-live-user.service","../vinux-live-user.service")
link("multi-user.target.wants/spice-vdagentd.service","/usr/lib/systemd/system/spice-vdagentd.service")

write("etc/xdg/kdeglobals","[General]\nColorScheme=BreezeDark\nAccentColor=145,169,255\n[Icons]\nTheme=breeze-dark\n")
write("etc/xdg/plasmarc","[Theme]\nname=breeze-dark\n")
write("usr/share/wallpapers/ViNux/contents/images/1920x1080.svg",Path("branding/wallpaper.svg").read_text())
write("etc/skel/.config/autostart/vinux-desktop.desktop","[Desktop Entry]\nType=Application\nName=ViNux desktop defaults\nExec=/usr/bin/bash /usr/local/bin/vinux-desktop-defaults\nX-KDE-autostart-phase=2\n")
write("usr/local/bin/vinux-desktop-defaults","#!/usr/bin/env bash\nset -u\nmarker=\"${XDG_CONFIG_HOME:-$HOME/.config}/vinux-desktop-003\"\ntest ! -e \"$marker\" || exit 0\nexec >>\"$HOME/.vinux-desktop-setup.log\" 2>&1\nfor attempt in {1..30}; do\n    if plasma-apply-wallpaperimage /usr/share/wallpapers/ViNux/contents/images/1920x1080.svg; then\n        sleep 3\n        plasma-apply-wallpaperimage /usr/share/wallpapers/ViNux/contents/images/1920x1080.svg || continue\n        qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'panels().forEach(function(p){p.widgets().forEach(function(w){if(w.type===\"org.kde.plasma.kickoff\"){w.currentConfigGroup=[\"General\"];w.writeConfig(\"icon\",\"vinux\");}});});' || true\n        mkdir -p \"$(dirname \"$marker\")\"\n        touch \"$marker\"\n        exit 0\n    fi\n    sleep 2\ndone\nexit 1\n")
# ViNux look-and-feel package, inheriting Breeze components.
import json
theme="usr/share/plasma/look-and-feel/org.vinux.desktop/"
write(theme+"metadata.json",json.dumps({"KPlugin":{"Id":"org.vinux.desktop","Name":"ViNux","Description":"Minimal dark desktop","Version":"0.0.4","License":"GPL-3.0"},"KPackageStructure":"Plasma/LookAndFeel"}))
write(theme+"contents/defaults","[kdeglobals][General]\nColorScheme=BreezeDark\nAccentColor=145,169,255\n[kdeglobals][Icons]\nTheme=breeze-dark\n[plasmarc][Theme]\nname=breeze-dark\n[Wallpaper]\nImage=ViNux\n")
write("usr/share/wallpapers/ViNux/metadata.json",json.dumps({"KPlugin":{"Id":"ViNux","Name":"ViNux","License":"GPL-3.0"},"KPackageStructure":"Wallpaper/Images"}))
write("etc/skel/.config/kdeglobals","[General]\nColorScheme=BreezeDark\nAccentColor=145,169,255\n[KDE]\nLookAndFeelPackage=org.vinux.desktop\n[Icons]\nTheme=breeze-dark\n")
write("etc/skel/.config/plasmarc","[Theme]\nname=breeze-dark\n")
write("usr/share/icons/hicolor/scalable/apps/vinux.svg",Path("branding/logo.svg").read_text())
write("usr/share/applications/vinux-welcome.desktop","[Desktop Entry]\nType=Application\nName=ViNux Welcome\nIcon=vinux\nExec=xdg-open /usr/share/vinux/welcome.html\nCategories=System;\n")
write("usr/share/vinux/welcome.html", """<!doctype html><meta charset="utf-8"><title>Welcome to ViNux</title><style>body{background:#101217;color:#fff;font:20px sans-serif;max-width:760px;margin:12vh auto;padding:24px}h1,a{color:#91a9ff}small{color:#aaa}</style><h1>Welcome to ViNux OS</h1><p>Less clutter. More gaming.</p><p>Explore KDE Plasma, Steam and gaming utilities from the application menu.</p><p><a href="https://github.com/Lejvar/ViNux-OS">Project and feedback</a></p><small>0.0.4-dev · Experimental live system · Installer preview</small>""")
# Set wallpaper and launcher through Plasma's layout API after shell startup.

old_autostart=root/"etc/xdg/autostart/vinux-desktop.desktop"
old_autostart.unlink(missing_ok=True)
# Keep Plasma's tested default bottom panel rather than replacing its layout.

for folder in ("efiboot","syslinux","grub"):
    for f in (p/folder).rglob("*.conf" if folder=="efiboot" else "*.cfg"):
        s=f.read_text()
        f.write_text(s.replace("Arch Linux","ViNux OS"))
PY
if command -v magick >/dev/null 2>&1; then
    magick -background '#101217' branding/wallpaper.svg -resize 640x480 -gravity center -extent 640x480 -colors 256 PNG8:archiso/syslinux/splash.png
else
    echo "Install imagemagick on the host to generate the custom BIOS splash."
fi
echo "ViNux profile prepared. Review changes with git status."

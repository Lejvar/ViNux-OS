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
for key,value in {"iso_name":"vinux","iso_label":"VINUX_001","iso_publisher":"ViNux OS","iso_application":"ViNux OS Live","iso_version":"0.0.1-dev"}.items():
    s=re.sub(r"^"+key+r"=.*$",lambda m:key+'="'+value+'"',s,flags=re.M)
f.write_text(s)
f=p/"packages.x86_64"
packages=set(f.read_text().splitlines())
packages.update("plasma-desktop plasma-workspace kwin sddm dolphin konsole firefox networkmanager plasma-nm pipewire pipewire-alsa pipewire-pulse wireplumber plasma-pa mesa vulkan-radeon vulkan-intel xorg-xwayland noto-fonts xdg-desktop-portal-kde kscreen".split())
f.write_text("\n".join(sorted(packages))+"\n")
root=p/"airootfs"
def write(name,data):
    f=root/name
    f.parent.mkdir(parents=True,exist_ok=True)
    f.write_text(data)
write("etc/hostname","vinux\n")
write("etc/motd","Welcome to ViNux OS 0.0.1-dev\n")
write("etc/os-release",'NAME="ViNux OS"\nPRETTY_NAME="ViNux OS 0.0.1-dev"\nID=vinux\nID_LIKE=arch\nVERSION_ID=0.0.1-dev\n')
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
for folder in ("efiboot","syslinux","grub"):
    for f in (p/folder).rglob("*.conf" if folder=="efiboot" else "*.cfg"):
        s=f.read_text()
        f.write_text(s.replace("Arch Linux","ViNux OS"))
PY
echo "ViNux profile prepared. Review changes with git status."

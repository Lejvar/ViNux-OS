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
for key,value in {"iso_name":"vinux","iso_label":"VINUX_002","iso_publisher":"ViNux OS","iso_application":"ViNux OS Live","iso_version":"0.0.2-dev"}.items():
    s=re.sub(r"^"+key+r"=.*$",lambda m:key+'="'+value+'"',s,flags=re.M)
f.write_text(s)
f=p/"packages.x86_64"
packages=set(f.read_text().splitlines())
packages.update("breeze breeze-icons plasma-desktop plasma-workspace kwin sddm dolphin konsole firefox networkmanager plasma-nm pipewire pipewire-alsa pipewire-pulse wireplumber plasma-pa mesa vulkan-radeon vulkan-intel xorg-xwayland noto-fonts xdg-desktop-portal-kde kscreen".split())
f.write_text("\n".join(sorted(packages))+"\n")
root=p/"airootfs"
def write(name,data):
    f=root/name
    f.parent.mkdir(parents=True,exist_ok=True)
    f.write_text(data)
write("etc/hostname","vinux\n")
write("etc/motd","Welcome to ViNux OS 0.0.2-dev\n")
write("etc/os-release",'NAME="ViNux OS"\nPRETTY_NAME="ViNux OS 0.0.2-dev"\nID=vinux\nID_LIKE=arch\nVERSION_ID=0.0.2-dev\n')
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

write("etc/xdg/kdeglobals","[General]\nColorScheme=BreezeDark\nAccentColor=145,169,255\n[Icons]\nTheme=breeze-dark\n")
write("etc/xdg/plasmarc","[Theme]\nname=breeze-dark\n")
write("usr/share/wallpapers/ViNux/contents/images/1920x1080.svg",Path("branding/wallpaper.svg").read_text())
write("etc/skel/.config/autostart/vinux-desktop.desktop","[Desktop Entry]\nType=Application\nName=ViNux desktop defaults\nExec=/usr/bin/bash /usr/local/bin/vinux-desktop-defaults\nX-KDE-autostart-phase=2\n")
write("usr/local/bin/vinux-desktop-defaults","#!/usr/bin/env bash\nset -u\nmarker=\"${XDG_CONFIG_HOME:-$HOME/.config}/vinux-desktop-002-final\"\ntest ! -e \"$marker\" || exit 0\nexec >>\"$HOME/.vinux-desktop-setup.log\" 2>&1\nsleep 10\nplasma-apply-lookandfeel -a org.kde.breezedark.desktop || exit 1\nplasma-apply-colorscheme --accent-color '#91a9ff' || exit 1\nsleep 5\nfor attempt in {1..15}; do\n    if plasma-apply-wallpaperimage /usr/share/wallpapers/ViNux/contents/images/1920x1080.svg; then\n        sleep 5\n        plasma-apply-wallpaperimage /usr/share/wallpapers/ViNux/contents/images/1920x1080.svg || continue\n        mkdir -p \"$(dirname \"$marker\")\"\n        touch \"$marker\"\n        exit 0\n    fi\n    sleep 2\ndone\nexit 1\n")
old_autostart=root/"etc/xdg/autostart/vinux-desktop.desktop"
old_autostart.unlink(missing_ok=True)
# Keep Plasma's tested default bottom panel rather than replacing its layout.

for folder in ("efiboot","syslinux","grub"):
    for f in (p/folder).rglob("*.conf" if folder=="efiboot" else "*.cfg"):
        s=f.read_text()
        f.write_text(s.replace("Arch Linux","ViNux OS"))
PY
echo "ViNux profile prepared. Review changes with git status."

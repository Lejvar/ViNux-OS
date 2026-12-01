"""Enumerate display-class PCI devices without requiring elevated access."""

import json
from pathlib import Path
import sys

VENDORS = {
    "0x1002": "AMD",
    "0x10de": "NVIDIA",
    "0x8086": "Intel",
}
VIRTUAL_VENDORS = {
    "0x1234": "QEMU",
    "0x1414": "Hyper-V",
    "0x15ad": "VMware",
    "0x1af4": "VirtIO",
    "0x1b36": "Red Hat / QXL",
    "0x80ee": "VirtualBox",
    "0x1ab8": "Parallels",
    "0x5853": "Xen",
}


def pci_value(device, key):
    try:
        return (device / key).read_text().strip()
    except OSError:
        return ""


def detect(directory=Path("/sys/bus/pci/devices")):
    devices = []
    for device in sorted(directory.glob("*")):
        if not pci_value(device, "class").startswith("0x03"):
            continue
        vendor = pci_value(device, "vendor")
        driver = device / "driver"
        devices.append({
            "address": device.name,
            "vendor": VENDORS.get(vendor, VIRTUAL_VENDORS.get(vendor, vendor or "Unknown")),
            "device": pci_value(device, "device"),
            "driver": driver.resolve().name if driver.is_symlink() else None,
            "virtual": vendor in VIRTUAL_VENDORS,
            "boot_vga": pci_value(device, "boot_vga") == "1",
        })
    return {
        "hybrid": sum(not device["virtual"] for device in devices) > 1,
        "devices": devices,
    }


if __name__ == "__main__":
    json.dump(detect(), sys.stdout, indent=2)
    print()

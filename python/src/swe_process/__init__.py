"""List the NVMe controllers, GPUs and RDMA devices of a Linux machine"""

import argparse
from pathlib import Path

CLASSES = {
    "nvme": "class/nvme/nvme*",
    "gpu": "class/drm/renderD*",
    "rdma": "class/infiniband/*",
}


def devices(kind: str, sysfs: Path = Path("/sys")) -> list[str]:
    found = sysfs.glob(CLASSES[kind])
    if kind == "gpu":
        # A GPU in partitions has a render node for each, and one is the PCI device
        found = (path for path in found if (path / "device/vendor").exists())
    return sorted(path.name for path in found)


def main() -> None:
    parser = argparse.ArgumentParser(prog="swe-process", description=__doc__)
    commands = parser.add_subparsers(required=True)
    command = commands.add_parser("list", help="print the names of the devices")
    command.add_argument("kind", choices=CLASSES)
    for name in devices(parser.parse_args().kind):
        print(name)

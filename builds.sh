#!/bin/sh
echo "This gate fails on purpose, to test a stack in the merge queue"; exit 1
# Install the build tools of this platform, then build, install and run the C library, the
# Python package and the tool from the source tree in the current directory. Run as
# root in a container of the platform.
set -eu

if command -v apt-get; then
	# build-essential has dpkg-architecture, which tells Meson where libraries go
	apt-get -qq update && apt-get -qq install -y build-essential meson python3-venv cargo
elif command -v dnf; then
	dnf -q install -y gcc meson python3 cargo
elif command -v zypper; then
	zypper -q --non-interactive install gcc meson python3 cargo
elif command -v apk; then
	apk add -q gcc musl-dev meson python3 cargo
elif command -v pacman; then
	pacman -Syq --noconfirm gcc meson python rust
fi > /dev/null

# The source tree can be read-only
work=$(mktemp -d)
cp -R . "$work/src"
cd "$work/src"

./install.sh ./python ./rust "$work"
for kind in nvme gpu rdma; do ./tests/devices.sh "$work" "$kind"; done
swe-process --version

echo "built with $(cc --version | head -1), $(python3 --version) and $(cargo --version)"

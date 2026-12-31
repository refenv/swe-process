#!/bin/sh
# Install the build tools of this platform, then build, install and run both packages
# from the source tree in the current directory. Run on the platform itself or as root
# in a container of it.
set -eu

if command -v apt-get; then
	apt-get -qq update && apt-get -qq install -y python3-venv cargo
elif command -v dnf; then
	dnf -q install -y python3 cargo
elif command -v zypper; then
	zypper -q --non-interactive install python3 cargo
elif command -v apk; then
	apk add -q python3 cargo
elif command -v pacman; then
	pacman -Syq --noconfirm python rust
fi > /dev/null

# The source tree can be read-only
work=$(mktemp -d)
cp -R . "$work/src"

python3 -m venv "$work/python"
"$work/python/bin/pip" install -q "$work/src/python"
"$work/python/bin/swe-process" list nvme

cargo install -q --locked --path "$work/src/rust" --root "$work/rust"
"$work/rust/bin/swe-process" list nvme

echo "built and installed with $(python3 --version) and $(cargo --version)"

#!/bin/sh
# Install the C library, the Python package, and the tool from the Rust crate:
# install.sh PYTHON_PACKAGE CRATE_DIRECTORY WORK
#
# Run as root in a guest or a container, as the library is installed in /usr and the
# tool in /usr/local. The Python package is installed in the environment WORK/python.
set -eu

meson setup "$3/c" "$(dirname "$0")/c" --prefix=/usr
meson test -C "$3/c" --print-errorlogs
meson install -C "$3/c"
ldconfig || true # musl has no cache of the libraries

python3 -m venv "$3/python"
"$3/python/bin/pip" install "$1"

cargo install --locked --path "$2" --target-dir "$3/rust" --root /usr/local

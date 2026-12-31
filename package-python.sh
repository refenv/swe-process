#!/usr/bin/env bash
# Build the Python sdist and wheel from the source archive: package-python.sh ARCHIVE DIRECTORY
#
# Fails for what PyPI would refuse, as a refusal after the release has been
# tagged is hard to repair.
set -euo pipefail

mkdir -p "$2"
out=$(cd "$2" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
tar -xzf "$1" -C "$work" --strip-components=1

pipx run build --outdir "$out" "$work/python"
pipx run twine check --strict "$out"/swe_process-*

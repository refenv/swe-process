#!/usr/bin/env bash
# Build the Rust crate from the source archive: package-rust.sh ARCHIVE DIRECTORY
#
# Fails for what crates.io would refuse, as a refusal after the release has been
# tagged is hard to repair.
set -euo pipefail

mkdir -p "$2"
out=$(cd "$2" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
tar -xzf "$1" -C "$work" --strip-components=1

cargo package --locked --manifest-path "$work/rust/Cargo.toml" --target-dir "$work/target"
cp "$work"/target/package/*.crate "$out/"

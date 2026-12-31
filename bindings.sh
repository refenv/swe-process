#!/usr/bin/env bash
# Generate the Python and Rust bindings from c/include/swe_process.h with yace
#
# With --check, fail if the files differ from what yace generates, and change nothing.
set -euo pipefail
cd "$(dirname "$0")"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
pipx run --spec yace==0.17.1 yace c/include/swe_process.h --meta c/yace.yaml \
	--emit python rust --no-check --output "$work"

status=0
while read -r from to; do
	if [ "${1:-}" != --check ]; then
		cp "$work/$from" "$to"
	elif ! diff -u "$to" "$work/$from"; then
		echo "$to is not what yace generates, run 'make bindings'"
		status=1
	fi
done <<'EOF'
python/swe_process.py python/src/swe_process/__init__.py
rust/bindings.rs rust/src/bindings.rs
rust/lib.rs rust/src/lib.rs
rust/build.rs rust/build.rs
EOF
exit $status

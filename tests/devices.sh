#!/bin/sh
# List the devices of a kind with the tool and from Python, and fail if the two differ:
# devices.sh WORK KIND [COUNT]
#
# WORK is that of install.sh. With COUNT, also fail for another number of devices.
set -eu

tool=$(swe-process list "$2")
python=$("$1/python/bin/python" - "$2" <<'EOF'
import sys

import swe_process

kind = swe_process.SweProcessKind[f"SWE_PROCESS_KIND_{sys.argv[1].upper()}"]
for device in swe_process.list(kind, None, 64):
    print(device.name.decode())
EOF
)

echo "$2:" $tool
test "$tool" = "$python"
test $# -lt 3 || test "$(echo $tool | wc -w)" -eq "$3"

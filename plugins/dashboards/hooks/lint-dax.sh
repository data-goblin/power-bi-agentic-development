#!/bin/bash

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)" || exit 0
SCRIPT="$HOOK_DIR/../skills/querying-fabric/scripts/lint_dax.py"
if [[ ! -f "$SCRIPT" ]]; then
    echo "dashboards: lint_dax.py not found at $SCRIPT, DAX lint skipped" >&2
    exit 0
fi

for PYTHON in python3 python; do
    "$PYTHON" -I -c 'import sys; sys.exit(sys.version_info < (3, 8))' >/dev/null 2>&1 &&
        exec "$PYTHON" -I "$SCRIPT" --hook
done
echo "dashboards: python 3.8+ not found, DAX lint skipped (install Python to enable it)" >&2
exit 0

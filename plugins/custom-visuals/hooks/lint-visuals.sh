#!/bin/bash

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)" || exit 0
grep -qiE "^all_hooks_enabled:[[:space:]]*(false|no|off)" "$HOOK_DIR/config.yaml" 2>/dev/null && exit 0

for PYTHON in python3 python; do
    "$PYTHON" -I -c 'import sys; sys.exit(sys.version_info < (3, 8))' >/dev/null 2>&1 &&
        exec "$PYTHON" -I "$HOOK_DIR/lint_visuals.py" --hook
done
echo "custom-visuals: python3 (3.8 or later) not found on PATH; Deneb and SVG lint skipped" >&2
exit 0

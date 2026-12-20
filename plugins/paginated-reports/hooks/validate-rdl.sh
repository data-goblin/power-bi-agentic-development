#!/bin/bash

INPUT=$(cat 2>/dev/null)
[[ "$INPUT" == *.[Rr][Dd][Ll]* ]] || exit 0
HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)" || exit 0
grep -qiE "^(all_hooks_enabled|rdl_validation):[[:space:]]*(false|no|off)" "$HOOK_DIR/config.yaml" 2>/dev/null && exit 0

VALIDATOR="$HOOK_DIR/../skills/paginated-report/scripts/validate_rdl.py"
if [[ ! -f "$VALIDATOR" ]]; then
    echo "paginated-reports: validator not found at $VALIDATOR; .rdl validation skipped" >&2
    exit 0
fi

for PYTHON in python3 python; do
    "$PYTHON" -I -c 'import sys; sys.exit(sys.version_info < (3, 8))' >/dev/null 2>&1 || continue
    printf '%s' "$INPUT" | "$PYTHON" -I "$VALIDATOR" --hook
    exit $?
done
echo "paginated-reports: python3 (3.8 or later) not found on PATH; .rdl validation skipped" >&2
exit 0

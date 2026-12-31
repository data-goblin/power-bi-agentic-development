#!/bin/bash

set -o pipefail
INPUT=$(cat 2>/dev/null)
[[ "$INPUT" == *.tmdl* ]] || exit 0
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]:-$0}")/lib.sh" 2>/dev/null || exit 0
cfg_enabled all_hooks_enabled && cfg_enabled tmdl_validate || exit 0

if ! command -v jq >/dev/null 2>&1; then
    note_once nojq "pbip hooks: jq is not installed, so PBIR and TMDL edits are not checked. Install jq, or run pbir validate and te validate by hand."
    exit 0
fi

FILE_PATH=$(edited_path) || exit 0
[[ "$FILE_PATH" == */*.tmdl ]] || exit 0

if ! TE=$(te_bin); then
    note_once note "pbip hooks: te (Tabular Editor CLI) is not installed, so TMDL edits are not validated. Install it from https://docs.tabulareditor.com/en/cli/ and the hook starts working; nothing is installed for you."
    exit 0
fi

ROOT="${FILE_PATH%/*}"
until [[ -f "$ROOT/model.tmdl" || -f "$ROOT/database.tmdl" ]]; do
    [[ "$ROOT" == */* ]] || exit 0
    ROOT="${ROOT%/*}"
done

OUT=$(run_limited 25 "$TE" validate --model "$ROOT" --errors-only --non-interactive 2>&1)
RC=$?
[[ $RC -eq 0 ]] && exit 0

if printf '%s' "$OUT" | grep -qE 'TmdlFormatException|TmdlSerializationException'; then
    printf 'TMDL validation failed (te validate --model "%s"):\n\n%s\n\nFix the TMDL before continuing. See the tmdl skill.\n' "$ROOT" "$(printf '%s' "$OUT" | head -25)" >&2
    exit 2
fi
if printf '%s' "$OUT" | grep -qE 'Exception|DAX[0-9]{4}|^Error'; then
    warn "te validate --model \"$ROOT\" reports problems; fix them before you finish, they may be mid-refactor:
$(printf '%s' "$OUT" | grep -v '^Validating' | head -20)"
    exit 0
fi
REASON=$(printf '%s' "$OUT" | grep -v '^Validating' | grep -m1 '[^[:space:]]')
note_once tefail "pbip hooks: te validate exited $RC without a TMDL error, so this edit was not validated${REASON:+: $REASON}"
exit 0

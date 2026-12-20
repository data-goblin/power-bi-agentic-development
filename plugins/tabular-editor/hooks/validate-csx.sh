#!/bin/bash

set -o pipefail
INPUT=$(cat 2>/dev/null)
[[ "$INPUT" == *.csx* ]] || exit 0
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]:-$0}")/lib.sh" 2>/dev/null || exit 0
cfg_enabled all_hooks_enabled && cfg_enabled csx_validate || exit 0

if ! command -v jq >/dev/null 2>&1; then
    note_once te-nojq "tabular-editor hooks: jq is not installed, so C# scripts are not compiled after edits."
    exit 0
fi

FILE_PATH=$(edited_path) || exit 0
[[ "$FILE_PATH" == *.csx ]] || exit 0

if ! TE=$(te_bin); then
    note_once te-note "tabular-editor hooks: te (Tabular Editor CLI) is not installed, so C# scripts are not compiled after edits. Install it from https://docs.tabulareditor.com/en/cli/; nothing is installed for you."
    exit 0
fi

OUT=$(run_limited 25 "$TE" script --validate --file "$FILE_PATH" --non-interactive 2>&1) && exit 0
warn "te script --validate --file \"$FILE_PATH\" failed. If the script targets the TE3 desktop app (WinForms, Selected, dialogs) this is expected; otherwise fix it:
$(printf '%s' "$OUT" | head -15)"
exit 0

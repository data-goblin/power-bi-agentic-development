#!/bin/bash
INPUT=$(cat 2>/dev/null)
field() { printf '%s' "$INPUT" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\\($2\\)\".*/\\1/p" | head -n 1; }

FILE=$(field file_path '[^"]*')
case "${FILE//\\\\//}" in
    *.Report/definition/*.json | *.Report/StaticResources/*.json) ;;
    *) exit 0 ;;
esac
command -v pbir >/dev/null 2>&1 || exit 0

STATE="${CLAUDE_PLUGIN_DATA:-${XDG_CACHE_HOME:-$HOME/.cache}/power-bi-agentic-development}/notes"
MARKER="$STATE/$(field session_id '[A-Za-z0-9_-]*')-pbir-nudge"
[[ -d "$MARKER" ]] && exit 0
mkdir -p "$STATE" 2>/dev/null && find "$STATE" -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rmdir {} + 2>/dev/null
mkdir "$MARKER" 2>/dev/null
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"This file belongs to a PBIR report. pbir set, add, rm and the visuals and theme commands validate their own writes; prefer them to hand-editing JSON, and run pbir validate after any manual change."}}'
exit 0

#!/bin/bash
INPUT=$(cat 2>/dev/null)
field() { printf '%s' "$INPUT" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\\($2\\)\".*/\\1/p" | head -n 1; }

FILES=$(field file_path '[^"]*')
[[ -n "$FILES" ]] || FILES=$(printf '%s' "$INPUT" | grep -oE '\*\*\* (Add|Update|Delete) File: ([^"\\]|\\\\)*')
printf '%s\n' "${FILES//\\\\//}" | grep -qE '\.Report/(definition|StaticResources)/.*\.json[[:space:]]*$' || exit 0
command -v pbir >/dev/null 2>&1 || exit 0

SID=$(field session_id '[A-Za-z0-9_-]\{1,\}')
STATE="${CLAUDE_PLUGIN_DATA:-${XDG_CACHE_HOME:-$HOME/.cache}/power-bi-agentic-development}/notes"
if [[ -n "$SID" ]]; then
    [[ -d "$STATE/$SID-pbir-nudge" ]] && exit 0
    mkdir -p "$STATE" 2>/dev/null && find "$STATE" -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rmdir {} + 2>/dev/null
    mkdir "$STATE/$SID-pbir-nudge" 2>/dev/null
fi
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","additionalContext":"This file belongs to a PBIR report. Change it with pbir (set, add, rm and the visuals and theme commands), which validates its own writes. If pbir does not support the operation, do not edit the JSON by hand: tell the user which operation is missing."}}'
exit 0

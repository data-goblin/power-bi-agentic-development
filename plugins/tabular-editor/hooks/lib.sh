#!/bin/bash

HOOK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)"
HOOK_CONFIG="$HOOK_DIR/config.yaml"

cfg_enabled() {
    ! grep -qiE "^$1:[[:space:]]*(false|no|off)" "$HOOK_CONFIG" 2>/dev/null
}

warn() {
    if command -v jq >/dev/null 2>&1; then
        jq -cn --arg m "$1" '{hookSpecificOutput:{hookEventName:"PostToolUse",additionalContext:$m}}'
    else
        printf '{"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"%s"}}\n' "$1"
    fi
}

note_once() {
    local key="$1" msg="$2" sid state
    state="${CLAUDE_PLUGIN_DATA:-${XDG_CACHE_HOME:-$HOME/.cache}/power-bi-agentic-development}/notes"
    sid=$(printf '%s' "$INPUT" | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([A-Za-z0-9_-]*\)".*/\1/p' | head -1)
    [[ -d "$state/$sid-$key" ]] && return 0
    mkdir -p "$state" 2>/dev/null && find "$state" -mindepth 1 -maxdepth 1 -type d -mtime +7 -exec rmdir {} + 2>/dev/null
    mkdir "$state/$sid-$key" 2>/dev/null
    printf '%s\n' "$msg" >&2
    warn "$msg"
}

te_bin() {
    local te managed="${XDG_DATA_HOME:-$HOME/.local/share}/tabular-editor-cli/te"
    te=$(command -v te 2>/dev/null) || return 1
    if [[ "$(head -c 2 "$te" 2>/dev/null | tr -d '\0')" == "#!" ]] && grep -q 'tabular-editor-cli' "$te" 2>/dev/null; then
        [[ -x "$managed" ]] || return 1
        te="$managed"
    fi
    printf '%s' "$te"
}

run_limited() {
    local secs="$1"; shift
    if command -v timeout >/dev/null 2>&1; then timeout "$secs" "$@"; else "$@"; fi
}

edited_path() {
    local path
    path=$(printf '%s' "$INPUT" | jq -r '
        select(.tool_name | IN("Write", "Edit", "write", "edit", "create"))
        | .tool_input | (.file_path // .path // empty) | gsub("\\\\"; "/")' 2>/dev/null)
    [[ -f "$path" ]] || return 1
    printf '%s' "$path"
}

#!/usr/bin/env bash

set -u
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

enabled() { ! grep -qiE "^$1:[[:space:]]*(false|no|off)" "$here/config.yaml" 2>/dev/null; }

is_windows() {
    [ "${PBI_DESKTOP_HOOKS_FORCE:-}" = 1 ] && return 0
    case "$(uname -s 2>/dev/null)" in MINGW* | MSYS* | CYGWIN*) return 0 ;; *) return 1 ;; esac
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

say_session() {
    if command -v jq >/dev/null 2>&1; then
        jq -cn --arg m "$1" '{systemMessage:$m, hookSpecificOutput:{hookEventName:"SessionStart", additionalContext:$m}}'
    else
        printf '%s\n' "$1"
    fi
}

cmd_session() {
    if ! is_windows; then
        say_session "pbi-desktop hooks are OFF on $(uname -s): Power BI Desktop and its local engine run only on Windows. Check TMDL or PBIP folders with 'te validate --model <folder>' instead."
    elif ! te_bin >/dev/null; then
        say_session "pbi-desktop hooks: 'te' (Tabular Editor CLI) is not installed, so model validation after saves is OFF."
    fi
}

saves_model() {
    local cmd="" script
    command -v jq >/dev/null 2>&1 && cmd="$(printf '%s' "$1" | jq -r '.tool_input // .toolArgs | if type == "string" then fromjson else . end | .command // empty' 2>/dev/null)"
    cmd="${cmd:-$1}"
    [[ "$cmd" == *SaveChanges* ]] && return 0
    script="$(printf '%s' "$cmd" | sed -nE "s/.*-File[[:space:]]+(\"([^\"]+\.ps1)\"|'([^']+\.ps1)'|([^\"'[:space:]]+\.ps1)).*/\2\3\4/p" | head -n1)"
    [ -f "$script" ] && grep -q 'SaveChanges' "$script" 2>/dev/null
}

validate_model() {
    local out rc
    out="$(timeout 50 "$TE" validate --local --errors-only --non-interactive 2>&1)"
    rc=$?
    if [ $rc -eq 1 ] && printf '%s' "$out" | grep -qE '^[[:space:]]*Errors:[[:space:]]+[1-9]'; then
        printf 'te validate --local found errors in the Desktop model:\n%s\n' "$out" >&2
        exit 2
    elif [ $rc -ne 0 ]; then
        printf 'pbi-desktop: te validate --local did not run (exit %s): %s\n' "$rc" "${out%%$'\n'*}" >&2
    fi
}

note_measure_metadata() {
    timeout 50 "$TE" bpa run --local -r "$here/measure-metadata-rules.json" --no-defaults --no-model-rules --non-interactive --output-format json 2>/dev/null |
        jq -c 'select((.summary.total // 0) > 0)
            | "Desktop model: \(.summary.total) measure findings (missing description, display folder or format string), e.g. \([.findings[].object] | unique | .[0:5] | join(", ")). Add them with te set."
            | {hookSpecificOutput:{hookEventName:"PostToolUse", additionalContext:.}}' 2>/dev/null
}

cmd_post() {
    local input
    input="$(cat)"
    [[ "$input" == *SaveChanges* || "$input" == *.ps1* ]] || return
    is_windows && saves_model "$input" || return
    if ! TE=$(te_bin); then
        echo "pbi-desktop: model validation skipped, 'te' is not installed." >&2
        return
    fi
    enabled model_validation && validate_model
    enabled measure_metadata && command -v jq >/dev/null 2>&1 && note_measure_metadata
}

enabled all_hooks_enabled || exit 0
case "${1:-}" in
    session) cmd_session ;;
    post) cmd_post ;;
    *) echo "usage: desktop-hooks.sh session|post" >&2 ;;
esac
exit 0

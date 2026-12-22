#!/bin/bash

set -o pipefail
INPUT=$(cat 2>/dev/null)
[[ "$INPUT" == *.Report[/\\]* ]] || exit 0
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]:-$0}")/lib.sh" 2>/dev/null || exit 0
cfg_enabled all_hooks_enabled || exit 0

if ! command -v jq >/dev/null 2>&1; then
    note_once nojq "pbip hooks: jq is not installed, so PBIR and TMDL edits are not checked. Install jq, or run pbir validate and te validate by hand."
    exit 0
fi

FILE_PATH=$(edited_path) || exit 0
case "$FILE_PATH" in *.Report/*.json | *.Report/*.pbir) ;; *) exit 0 ;; esac

REPORT_ROOT="${FILE_PATH%%.Report/*}.Report"
REL="${FILE_PATH#*.Report/}"
DIR="${FILE_PATH%/*}"
BASENAME="${FILE_PATH##*/}"
NAME_RULE='^[[:alnum:]_-]{1,50}$'

fail() {
    printf 'PBIR validation failed: %s\n\n%s\n\nSee the pbir-format skill; prefer pbir commands over hand-editing PBIR JSON.\n' "$FILE_PATH" "$1" >&2
    exit 2
}

name_of() { jq_text '.name // empty' "$1"; }

check_names() {
    local segs seg name
    if [[ "$REL" == definition/pages/*/* ]]; then
        IFS='/' read -r -a segs <<< "${REL%/*}"
        for seg in "${segs[2]:-}" "${segs[4]:-}"; do
            [[ -z "$seg" || "$seg" =~ $NAME_RULE ]] ||
                fail "Folder name '$seg' breaks the naming rule: letters, digits, underscore or hyphen, at most 50 characters. Desktop silently ignores the page or visual in a folder with any other name."
        done
    fi
    case "$BASENAME" in visual.json | page.json) ;; *) return ;; esac
    name=$(name_of "$FILE_PATH")
    [[ -z "$name" || "$name" =~ $NAME_RULE ]] ||
        fail "The name '$name' breaks the naming rule: letters, digits, underscore or hyphen, at most 50 characters. Desktop silently ignores the object."
}

check_binding() {
    local kind target item found
    { read -r kind; read -r target; read -r item; } < <(jq_text '
        def part($re): first(capture($re; "i").name | sub("\\s+$"; ""));
        (.datasetReference | objects) as $ref
        | [$ref.byPath, $ref.byConnection] as $both
        | if ($both | map(values) | length) != 1 then empty
          elif ($ref.byPath | type) == "object" then "path", ($ref.byPath.path // "")
          elif ($ref.byConnection | type) == "object" then
            ($ref.byConnection.connectionString // "" | gsub("\\s+"; " ")) as $conn
            | "connection", $conn,
              ($conn | part("v1\\.0/[^/;\"]+/(?<name>[^;\"]+)") as $workspace
                | part("(^|;)\\s*initial catalog\\s*=\\s*\"?(?<name>[^;\"]+)") as $model
                | "/\($workspace).Workspace/\($model).SemanticModel")
          else empty end' "$FILE_PATH")
    case "$kind" in
        path)
            [[ -n "$target" ]] || fail "datasetReference.byPath.path is empty."
            cfg_enabled bypath_exists && [[ ! -d "$DIR/$target" ]] &&
                fail "byPath points at $target, which does not exist relative to definition.pbir."
            ;;
        connection)
            [[ -n "$target" ]] || fail "datasetReference.byConnection.connectionString is empty."
            [[ -n "$item" ]] && grep -qE '^fab_exists:[[:space:]]*true' "$HOOK_CONFIG" 2>/dev/null || return 0
            if ! command -v fab >/dev/null 2>&1; then
                note_once nofab "pbip hooks: fab_exists is on but fab is not installed; the byConnection model was not checked."
                return 0
            fi
            found=$(run_limited 10 fab exists "$item" 2>/dev/null)
            [[ "$found" == *false* ]] && warn "fab exists says $item is missing, or your fab login cannot see it. Check: fab auth status"
            ;;
        *) fail "datasetReference needs exactly one of byPath or byConnection, as an object." ;;
    esac
    return 0
}

check_with_pbir() {
    local out rc tail errors loose
    out=$(run_limited 25 pbir --output-format json validate "$REPORT_ROOT" --verbose 2>/dev/null)
    rc=$?
    [[ $rc -eq 0 ]] && return
    if [[ $rc -ne 1 ]]; then
        note_once pbirfail "pbip hooks: pbir validate did not finish (exit $rc), so this edit was not schema-checked."
        return
    fi
    case "$REL" in
        */visuals/*/*.json) tail="$(name_of "$DIR/../../page.json")/$(name_of "$DIR/visual.json")/$BASENAME" ;;
        */page.json) tail="$(name_of "$FILE_PATH")/$BASENAME" ;;
        *) tail="$BASENAME" ;;
    esac
    if ! errors=$(printf '%s' "$out" | jq_text --arg tail "$tail" --arg rel "${REL#definition/}" '
        if has("errors") then .errors[] else error("no errors key") end
        | (.location // "") as $at
        | select($at == $tail or $at == $rel or ($at | endswith("/" + $tail)))
        | "\(.code) \($at): \(.message)"'); then
        note_once pbirshape "pbip hooks: this pbir version prints a validate report the hook cannot read, so this edit was not schema-checked. Upgrade pbir-cli."
        return
    fi
    [[ -z "$errors" ]] || fail "pbir validate reports errors in this file:
$(printf '%s' "$errors" | head -20)"
    loose=$(printf '%s' "$out" | jq_text '.errors[] | select((.location // "") == "") | "\(.code): \(.message)"')
    [[ -z "$loose" ]] || warn "pbir validate reports errors in $REPORT_ROOT without naming a file; this edit may not be the cause:
$(printf '%s' "$loose" | head -20)"
}

check_required_fields() {
    local required missing schema
    local base='https://developer.microsoft.com/json-schemas/fabric/item/report' expected='definition/...' pattern='/definition/'
    case "$BASENAME" in
        visual.json) required='["$schema","name","position"]' ;;
        page.json) required='["$schema","name","displayName","displayOption"]' ;;
        report.json) required='["$schema","themeCollection"]' ;;
        definition.pbir) required='["$schema","version","datasetReference"]'
            expected='definitionProperties/<version>/schema.json' pattern='/definitionProperties/[0-9]+\.[0-9]+\.[0-9]+/schema\.json$' ;;
        *) return ;;
    esac
    missing=$(jq_text --argjson required "$required" '$required - keys | join(", ")' "$FILE_PATH")
    [[ -z "$missing" ]] || fail "Missing required properties: $missing"
    schema=$(jq_text '."$schema"' "$FILE_PATH")
    [[ "$schema" == "$base"/* && "${schema#"$base"}" =~ ^$pattern ]] ||
        fail "Unexpected \$schema: $schema (expected $base/$expected)"
}

if ! ERR=$(jq empty "$FILE_PATH" 2>&1); then
    cfg_enabled json_syntax && fail "Invalid JSON: $ERR"
    exit 0
fi
cfg_enabled name_format && check_names
[[ "$REL" == definition.pbir ]] && check_binding

if ! command -v pbir >/dev/null 2>&1; then
    note_once nopbir "pbip hooks: pbir is not installed, so PBIR edits get only the JSON, naming, binding and required-field checks. Install it with: uv tool install pbir-cli"
elif cfg_enabled pbir_validate; then
    check_with_pbir
    exit 0
fi
cfg_enabled required_fields && check_required_fields
exit 0

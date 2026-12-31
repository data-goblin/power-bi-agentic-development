---
name: pbir-cli
description: Use the pbir CLI to inspect, edit, validate, render or publish a local Power BI report. Covers PBIR paths, field bindings, filters, bookmarks, conditional formatting and report measures.
---

# Working with Power BI reports through `pbir`

Needs pbir-cli 1.0.0 or later (`pbir --version`). The 0.9.x forms `cat`, `visuals title` and a per-command `--json` fail on 1.0.0.

## Rules

1. **Never write, copy or patch report JSON.** Use `pbir` for every mutation; it validates its own writes. If no command exposes the change, stop and report the missing capability. Reading with `pbir get` (`pbir --output-format pbir get <path>` for the raw JSON) is fine.
2. **Discover before setting.** `pbir schema describe <type> [object]` lists objects, property names, types and enums; `pbir schema roles <type>` lists data roles (names differ per type: `Y` on a gauge, `Group` on a treemap, `Data` on `cardVisual`, `Values` on the legacy `card`). Do not guess property or role names.
3. **Theme first.** `pbir visuals format <visual>` shows the effective cascade with a source label per value (default, wildcard, visualType, visual). Change what applies to every visual of a type with `pbir theme set-formatting`; use `pbir set <visual> title.show=true` (or `background.*`, `border.*`) only for one-off overrides. Details: [theme cascade](../../wiki/report-theme-cascade.md).
4. Read the canvas dimensions with `pbir get "Report.Report/Page.Page" -p width -p height`. Check the title position before placing content. See `create-pbi-report` for new pages.
5. **Validate after each coherent batch, not each command.** `pbir validate "Report.Report" --all` (schema, fields, QA, semantic catalog, theme); `pbir bpa run "Report.Report" --fail-on error` for governance and layout rules. `--fields` needs the model reachable.
6. **Rendering is the only proof a change worked.** QA detects bounding-box overlaps. Check truncation and the displayed values in the render. Loop and caveats: [render verification](../../wiki/pbir-render-verification.md).
7. **Ask before anything that leaves the machine** (`pbir publish`, `pbir usage --model`) and before destructive commands (`pbir visuals clear-formatting`, `pbir rm` with a glob).

## Desktop bridge (Windows only)

When the user says the report is open in Power BI Desktop, run `pbir desktop list` first: it maps each running instance to its file and confirms the bridge works. After a batch: `pbir desktop refresh "Report.Report"` then `pbir desktop screenshot "Report.Report/Page.Page" -o verify.png` and read the PNG.

On macOS and Linux every `pbir desktop` command fails. Instead, ask permission, publish to a sandbox workspace and inspect the render in a browser. Do not retry the bridge after every change. Setup, `.pbix` limits and troubleshooting: [Desktop bridge](../../wiki/pbir-desktop-bridge.md).

## Path syntax

`Report.Report/Page.Page/Visual.Visual`. Below a report, `.Page` and `.Visual` are optional; other kinds need their suffix. Quote paths with spaces or wildcards.

- Properties are never part of the path: read with `pbir get <path> -p title.text`, write with `pbir set <path> title.text=Sales title.show=true`, remove with `pbir set <path> --unset title.text`
- Filters are `"R.Report/<name>.Filter"`; `pbir mv`, `pbir rm` and the `pbir filters` subcommands also take `"R.Report/<Table>.<Field>.Filter"`, but `get` and `set` need the name or display name. Bookmarks are `"R.Report/<name>.Bookmark"`
- `pbir set` changes reports, pages and visuals only; use `pbir filters set|hide|lock` for filters
- A glob starts at a report (`"R.Report/**/*.Visual"`); a bare `**/*.Visual` is refused. `set` or `rm` on several objects needs `-f` (run `--dry-run` first)
- `--where visualType=card` narrows a glob by exact value; repeat `--where` to require several
- Workspace destinations end in `.Workspace`

## Command details

- **Exit codes**: 0 done, 1 findings or part of the work (a `validate` error), 2 failed and nothing changed.
- **Machine output**: the global `pbir --output-format json <command>`. Commands have no `--json` flag, and global flags go before the command.
- **Typed field references**: `Table.Field.Measure|Column|Hierarchy` wherever a command writes a field; an untyped name is refused with the typed fix. A write that names a field checks it against the model and exits 2 when the model cannot load; `--no-model-check` writes the names unchecked, so ask before using it.
- **`--skip`** (global) takes `structure, schema, fields, enums, qa, semantic, theme` or `all` (comma-separated or repeated); `--rawdog` skips all. Prefer fixing the cause.
- **`pbir publish` takes positional arguments**: `pbir publish "R.Report" "WS.Workspace/R.Report" -f`; with no destination it overwrites the saved link (`pbir report link`). Publish a `.pbix` as a `.pbix`; never convert and then publish the PBIR folder.
- Check names with `pbir model "R.Report" -d`. Bind with `pbir visuals bind "R.Report/P.Page/V.Visual" --add "Data:Sales.Revenue.Measure"`. In DAX use `'Table'[Column]` and `[Measure]`.
- `pbir add filter "R.Report" --field "Table.Column.Column"` adds a filter to that report, page or visual; a measure filter needs `--filter-type Advanced --operator <op>` on a visual.
- **DMVs fail on thin reports.** `pbir model -q` against a `byConnection` report runs EVALUATE only (`INFO.TABLES()` returns 400); use `pbir model -d` for schema. Thick reports (`byPath`) open in Desktop query the local engine.
- **Extension measures**: `pbir dax measures add "R.Report" -t <table> -n <name> -e <dax> -d <type>`; the table must exist in the model. Give `-d` (`Text` for colours and image URLs, `Double` or `Integer` for numbers), because Power BI hides a measure of the wrong type from the conditional-formatting picker. Recipes: [extension measures](../../wiki/pbir-extension-measures.md).
- **Conditional formatting** is created with `pbir visuals cf`, read with `pbir get <visual> -p dataPoint.fill.cf`, edited with `pbir set <visual> dataPoint.fill.cf.gradient.min.color=bad` and removed with `pbir set <visual> --unset dataPoint.fill.cf`. A wrong selector shape renders nothing without any error. When the driving field is not the formatted one, name the formatted field: `--target-field` with `--gradient|--rules|--icons|--data-bars`, `--field` with `--measure`. Details: [conditional formatting](../../wiki/pbir-conditional-formatting.md).
- **A valid write can still be renderer-inert** (selector-scoped objects on New Card and similar). Compare with `pbir --output-format pbir get` of a manually formatted visual before inventing a path.
- **Native table values have no vertical-alignment property.** Tighten rows with `pbir set <visual> grid.rowPadding=0`; do not invent `values.verticalAlignment`.
- **Schema version errors**: `pbir schema upgrade "Report.Report" --dry-run`, then without `--dry-run`. The schemas ship with pbir, so nothing is downloaded.
- Use `pbir visuals python` or `pbir visuals r` to update existing scripts. See `script-visuals` for migration before May 2027.

## Which command for what

```yaml
explore:        pbir ls [--tree -v], pbir find, pbir get, pbir model -d, pbir fields list, pbir filters list
create:         pbir new report, pbir add page|visual|filter|bookmark|title, pbir download (remote report to local)
bind fields:    pbir visuals bind -a "Role:Table.Field.Measure", pbir fields replace|replace-table|find (renames across a report)
format:         pbir set|get, pbir theme *, pbir visuals format|cf|preset|clear-formatting, pbir color list|replace, pbir fonts list|replace
layout:         pbir set <visual> position.x=|position.y=, pbir visuals resize|align|snap|z-order|group|mobile, pbir pages resize|type|conform
rename, move:   pbir mv <source> <destination>
interactions:   pbir pages interactions|drillthrough|set-tooltip, pbir visuals action, pbir bookmarks *, pbir filters pane-*
audit:          pbir validate, pbir bpa run|fix|rules, pbir usage, pbir access, pbir visuals test|query
bulk:           pbir batch plan|run (reviewed JSON spec; run --plan-digest refuses a drifted plan), pbir batch ops
```

## Report and model together

`te mv` cascades model-internal references but cannot see report bindings, so every model rename or move is followed by `pbir fields replace` or `pbir fields replace-table` (dry run first) and `pbir validate --fields`. Full order of operations: [rename cascade](../../wiki/pbir-model-rename-cascade.md).

## Auditing and usage

`pbir --output-format json bpa run "R.Report" --fail-on error` is the audit gate (findings grouped by rule; `--verbose` lists every violation). Rules come from `pbir bpa rules list` and extend with `--rules team-rules.json`; `pbir bpa fix "R.Report" --dry-run` previews the fixes. `pbir usage` (views, viewers, pages, load times) and `pbir access` (who can open it, at what tier) use the `pbir auth login` sign-in; `--model` creates a hidden usage model in the workspace and needs Contributor, so ask first. Interpretation lives in the `review-report` skill.

## Related skills

- `create-pbi-report`: owns the new-report workflow; do not rebuild it here
- `pbi-report-design`: design judgement (layout, color, KPI, mobile, filter pane)
- `modifying-theme-json`: palette, text classes and theme cleanup
- `pbip` plugin (`pbir-format`, `pbip`, `tmdl`): file formats, read-only context

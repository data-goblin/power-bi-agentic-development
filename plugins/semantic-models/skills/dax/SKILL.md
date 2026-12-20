---
name: dax
description: Profile slow DAX measures and visual queries with server timings, xmSQL and CallbackDataID. Verify rewrites and diagnose SUMMARIZECOLUMNS or calendar time intelligence regressions.
---

# DAX performance tuning

## Rules

- Capture a baseline before changing a measure or UDF. Get approval before changing the visual query, model structure or Delta layout. Work on a copy for structural changes.
- Follow the `semantic-model` object reference conventions. Compare identical filter contexts and verify every result row, column and value before accepting a speedup.
- `te query` defaults to 100 rows. Set `--limit` above the expected row count, confirm neither export is truncated and use a stable sort for the diff. Confirm permission to clear the server cache before cold runs.

## Loop

```bash
te query --file q.dax --trace --cold --runs 10 --plan -s "$WS" -d "$MODEL"
te query --file q.dax --limit "$ROW_LIMIT" -o before.csv -s "$WS" -d "$MODEL"
```

Validate local edits with `te validate --errors-only --model <folder>`. Repeat both queries against the revised model with the same settings, saving the second result to `after.csv`.

- `--runs N` implies `--trace --cold` per run; compare medians and drop the first run. `--plan` needs `--trace` and may be missing on Fabric
- Local Desktop model on Windows: add `--local`. Direct Lake models are not exposed through the Desktop proxy; use the workspace endpoint
- Visual queries: get the real query from Performance Analyzer (copy query) or `connect-pbid` trace capture, then `DEFINE` every measure it uses so the trace shows the full expression
- Per-step values inside a measure: `EVALUATEANDLOG` (Desktop only, `connect-pbid`)

## Reading the trace

Fix in this order: callbacks, FE time, SE query count, then data volume and parallelism. Full cue table: [references/signals.md](references/signals.md)

## Changes that can affect results

- SUMMARIZECOLUMNS in measures changed in June 2024: GroupBy columns are no longer filtered by columns of other tables (SelfValue), rows fully covered by one TREATAS are validated, and mixing KeepFilters with plain filters in one table cluster errors. A "faster" rewrite to SUMMARIZECOLUMNS can change rows. `SUMMARIZE` keeps the old behaviour. Source: https://learn.microsoft.com/en-us/dax/summarizecolumns-function-dax
- Calendar-based time intelligence is still preview and Desktop/TMDL-authored only (no service authoring, no live or composite models); Learn advises against offset columns on date tables except in special cases. `DATEADD` takes `extension` (precise, extended, endaligned) and `truncation` (anchored, blank) with calendars. Source: https://learn.microsoft.com/en-us/power-bi/transform-model/desktop-time-intelligence
- UDFs: [wiki/udf-authoring.md](../../wiki/udf-authoring.md); dynamic format strings from a UDF library: [wiki/daxlib-formatstring-udfs.md](../../wiki/daxlib-formatstring-udfs.md)
- Model metadata through DAX: `INFO.*` functions run in `te query` and DAX query view

---
name: semantic-model
description: Create, change or audit Power BI and Analysis Services model objects. Use for measures, relationships, RLS, calculation groups, Direct Lake framing, incremental refresh policy, Copilot metadata and VertiPaq reviews.
---

# Semantic models with te

## Rules

- In expressions and metadata, write `'Table'[Column]` and `[Measure]`. Always single-quote the table for columns and omit it for measures. Check with `te bpa run -r rules/model-rules.json`.
- Inspect the object with `te get <path> --properties`. Use `te script` for operations the writable properties cannot express.
- Pass `--model <path>` or `-s <workspace> -d <model>` on every call unless the shell shares a connection. Preview edits before adding `--save`.
- Get approval for remote writes. Preview `te refresh` and `te deploy` before using `--execute`. `te test run` queries a live model immediately.
- After every change batch: `te validate --errors-only`, then the BPA gate below. Add relationships before measures that use `RELATED()` or cross-table `CALCULATE()`, or save fails with `DAX0002`
- Renaming or moving an object can break reports and other models: run `lineage-analysis` first, then propagate with `pbir-cli`

## Model operations

Use `te-cli` for command syntax, `connect-pbid` for Desktop traces and `fabric-cli` for service-only settings. These are independent examples with an active connection. The metadata script ships with `te-cli`.

```bash
te list Relationships --output-format json     # names, cardinality, objectPath (Relationships/<guid>)
te add "Orders[Customer Key]->Customers[Customer Key]" --save   # relationship: no -t
te set "Relationships/<guid>" -p CrossFilteringBehavior=BothDirections --save
te add "Variants" -t CalcGroup --save ; te add "Variants/Plain" -t CalcItem -p Expression='SELECTEDMEASURE ()' --save
te add Region -t Role --save                        # types: Table CalcGroup CalcItem Measure KPI Calendar Function Role TablePermission Member ...
te add Orders -t Table --mode directlake --source-table dbo.Orders --save
te set Orders/RefreshPolicy -p RollingWindowPeriods=5 -p RollingWindowGranularity=Year -p IncrementalPeriods=10 -p IncrementalGranularity=Day --save
te set Orders -p RefreshPolicy=null --save           # remove the policy
te set . -p DirectLakeBehavior=DirectLakeOnly --save
te refresh --type automatic --execute               # Direct Lake framing; without --execute only the TMSL prints
te refresh --apply-refresh-policy Orders --execute   # --partition cannot be combined with --table
te script --file manage-ai-metadata.csx --save
te test run --ci github
```

## Review

```bash
te validate --errors-only --model <model>
te bpa run --model <model> -r rules/model-rules.json --fail-on error
te deps --unused --hidden --model <model>
te vertipaq --columns --detail --top 25
te test snapshot --output-file before.json   # then --diff before.json after a change
```

- `rules/model-rules.json` adds house rules to the built-in BPA rules: unquoted table in a column reference, table-prefixed measure reference, fail-open RLS (a filter branch ending in `TRUE()`), visible measures without description or display folder. Built-ins already cover missing format strings, auto date tables, hidden foreign keys and IsAvailableInMdx
- Read order for findings: fail-open RLS and limited relationships that drop rows, then memory (high-cardinality columns, unsplit DateTime, auto date/time), then DAX correctness, then documentation. Report file locations, not essays

## Model behaviour

- Adding any calculation group makes every measure variant: dynamic format strings that reuse a measure and arithmetic items on text measures fail. See [wiki/calculation-groups.md](../../wiki/calculation-groups.md)
- RLS written as `IF(cond, filter, TRUE())` fails open. Return `FALSE()` or a mapping-table lookup for the fallback. Bidirectional security filtering on the one side needs `SecurityFilteringBehavior`. Perspectives and display folders are not security
- Direct Lake: one-side relationship keys must be unique or queries fail at runtime; Direct Lake on OneLake has no DirectQuery fallback; a table made over XMLA stays unprocessed until a refresh frames it. See [wiki/direct-lake.md](../../wiki/direct-lake.md)
- Incremental refresh needs `RangeStart`/`RangeEnd` DateTime parameters, a half-open filter that folds, and the policy on the table. See [wiki/incremental-refresh.md](../../wiki/incremental-refresh.md)
- Calculation items do not apply to implicit measures; Desktop forces `DiscourageImplicitMeasures` on when the first group is added, so set it (`te set . -p DiscourageImplicitMeasures=true`) when adding groups with `te`
- Storage mode is `--mode` on `te add -t Table`, or a partition-level property on an existing table
- Copilot reads only the first 200 characters of a description. Prep data for AI holds three separate features: the AI data schema, verified answers and AI instructions; hiding a field does not remove it from Copilot. See [wiki/copilot-ai-metadata.md](../../wiki/copilot-ai-metadata.md)
- Hybrid (real-time) tables force related dimensions to Dual and need automatic page refresh in reports to show the live partition
- Aggregations: map `AlternateOf` with `te set` on the aggregation column (`te get <column> --properties` shows it read/write) and hide the aggregation table
- Time intelligence: calendar-based is preview and authored only in Desktop or TMDL; a date table needs "mark as date table" for classic functions

---
name: querying-fabric
description: Build or debug Claude Dashboard datasets with the Fabric connector. Use run_dax_query or run_sql_query for KPIs, crossfilter parameters and chart data.
---

# Querying Fabric for Claude Dashboards

## Rules

1. Reuse existing model measures as `[Measure]`. Recomputing a ratio in the client can change totals.
2. Show KPI value, target and trend. Use a model target or a labelled user target. If neither exists, name the actual comparison period and mark the target missing.
3. **Crossfilter through parameters.** Selections reach queries as `@name` parameters in `run_dax_query`'s `parameters`, never spliced into the query text ([crossfilter parameters](../../wiki/dashboard-crossfilter-parameters.md)).
4. **Read before writing.** Schema first, then queries; one query per visual grain ([query shapes](../../wiki/dashboard-dax-query-patterns.md)).
5. **Test every query with `run_dax_query` before the dashboard uses it**, with each parameter set and cleared, and compare one KPI with the unfiltered measure or a figure the user trusts.
6. **Do not format in DAX.** `FORMAT()` returns text that cannot be charted or sorted; return numbers.
7. **Derive "current" from the data** (`MAX` of the fact date or the model's date flags), never a hard-coded year or `DATE(...)` literal.

## Workflow

1. **Find the model.** `list_models`, or `find_items` with `types: ["SemanticModel"]`; `resolve_item` for a URL. Confirm with the user when dev, test and prod copies look alike.
2. **Read the schema.** `get_model_schema` with `part` `Measures`, then `Columns` and `Relationships` for the tables you slice by. Read descriptions, display folders, format strings and expressions. Look for data-quality columns (estimated, imputed, provisional, is-complete) and decide which rows count; apply that filter in every query or the dashboard averages fabricated rows.
3. **Pick the answer.** The measures, the target per KPI, the trend grain (the grain the business reviews, 12 to 24 periods) and the dimensions users will click.
4. **Write, lint, run.** Save each query to a `.dax` file; the plugin's hook lints it on write, or run `python3 <skill dir>/scripts/lint_dax.py queries/*.dax` (exit 1 on a warning, advice never fails). Then `run_dax_query` (`model`, `query`, `parameters`, `maxRows`, default 1000). Zero rows or a column of nulls usually means a missing selection or a filter on the wrong column.
5. **Benchmark when it matters**: `te query --file q.dax --runs 5` ([benchmarks](../../wiki/dashboard-query-benchmarks.md)).

Results are capped by `maxRows` and by some connectors' response size (both flagged `truncated: true`). Aggregate in DAX or use `TOPN` instead of raising the cap. Queries run as the signed-in user, so row-level security applies and two users can see different numbers.

## Measures that need a selection

Many enterprise models return BLANK unless a slicer table has one value selected (reporting currency, value unit, scenario). A measure like `MAX ( 'Exchange Rate'[Rate] )` instead returns a number several times too high, with no selection and no warning.

- Read the expression and description of every measure you use, and look for disconnected tables (`Selected Unit`, `Exchange Rate`, `Selected Period`)
- `get_model_schema` returns empty expressions when the user may not read them: rely on names, descriptions and format strings, and test the measure at a known grain first
- When the model lacks a needed metric, say so, name the closest measures and suggest adding it to the model; if the user still wants it in the dashboard, compute it from existing measures and label it a dashboard-only calculation

Keep BLANK results when grouping. Replacing them with zero can return every combination. Use the [query examples](../../wiki/dashboard-dax-query-patterns.md) for window comparisons and grouped measures. Check performance against the actual model.

## Lakehouses and warehouses

For SQL-only data use `get_sql_schema` and `run_sql_query` with a single read-only `SELECT` and `@name` parameters. Prefer published reporting views.

## Troubleshooting

```yaml
model not found:            list_models with part of the name; use workspace/model to disambiguate
blank KPI or empty result:  the measure needs a slicer selection, or a filter hits a column with no matching values
numbers differ from report: the query re-aggregates raw columns or misses a filter the report applies (page, report, slicer default)
every combination returned: a measure in the query never returns BLANK (+ 0, COALESCE, DIVIDE with 0)
time intelligence wrong:    no date context in the query, or the model's date table is not marked
```

Upstream reference for DAX authoring: `dax-authoring` in [microsoft/rayfin](https://github.com/microsoft/rayfin/tree/main/samples/data-app/.agents/skills/dax-authoring) (MIT); attribution in `ATTRIBUTIONS.md`.

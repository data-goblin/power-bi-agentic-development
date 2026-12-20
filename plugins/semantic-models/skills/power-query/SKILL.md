---
name: power-query
description: Preview a Power Query M partition against its source with Dataflow Gen2 executeQuery. Diagnose folding, RangeStart and RangeEnd filters, Lakehouse navigation and Arrow errors.
---

# Power Query partitions

## Rules

- Check folding with View Native Query or the source query history. Test the actual connector and step sequence. A list of M functions cannot establish folding. See [Learn](https://learn.microsoft.com/en-us/power-bi/guidance/power-query-folding).
- Incremental refresh: filter `>= RangeStart and < RangeEnd` (half-open) on a DateTime column, and the filter must fold. Policy and prerequisites: [wiki/incremental-refresh.md](../../wiki/incremental-refresh.md)
- `Value.NativeQuery(Source, sql, null, [EnableFolding = true])` lets later steps fold over the native query

## Run an expression against the source

`POST https://api.fabric.microsoft.com/v1/workspaces/{ws}/dataflows/{df}/executeQuery` with `{"queryName": "Result", "customMashupDocument": "<section document>"}`. Learn: https://learn.microsoft.com/en-us/rest/api/fabric/dataflow/query-execution/execute-query

- Use a Dataflow Gen2 with execution rights (`Dataflow.Execute.All` or `Item.Execute.All`). Bind the source connection to the dataflow in the portal before running. Creating a connection with `fab mkdir` alone does not bind it.
- Maximum run time is 230 seconds; the response may be 202 (long running operation, poll `Location`) or 429 (honour `Retry-After`)
- `Accept: application/vnd.apache.arrow.stream;pq-arrow-version=1` (version 2 is not supported through an on-premises gateway). Errors arrive in an extra column named `PQ Arrow Metadata`
- The document is a section: `section Section1; shared SqlEndpoint = "..."; shared Result = let ... in ...;` with model parameters inlined as `shared` values and `RangeStart`/`RangeEnd` as concrete datetimes. The `shared` name must equal `queryName`
- Preview a step by ending the `let` at it, and add `Table.FirstN(step, 100)`

```bash
az login
uv run --with pyarrow --with pandas python scripts/execute_m.py -w <workspace-guid> -d <dataflow-guid> --stdin -n 20 < mashup.m
```

Read the partition expression with `te get "Sales/Partitions/Sales" -p Expression --model <folder>`. Get shared parameters with `fab get "<ws>.Workspace/<model>.SemanticModel" -f -q "definition.parts[?path=='definition/expressions.tmdl'].payload"`. Decode the base64 payload before extracting values.

`te validate` does not execute M. Verify source access and the result with the runner.

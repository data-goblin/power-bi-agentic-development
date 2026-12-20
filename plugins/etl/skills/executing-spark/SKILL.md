---
name: executing-spark
description: Run ephemeral Fabric Spark jobs through the lakehouse Livy API. Use for interactive sessions or one-shot batches without a notebook item.
---

# Executing Spark in Fabric without a notebook

## Rules

- Estimate CU use before starting a session or batch. Spark background usage is smoothed over 24 hours. See `fabric-cli` for capacity costs and [Learn](https://learn.microsoft.com/en-us/fabric/data-engineering/api-livy-overview) for the API.
- Base URL `https://api.fabric.microsoft.com/v1/workspaces/{wsId}/lakehouses/{lhId}/livyapi/versions/2023-12-01`; ids from `fab get ... -q id`
- Auth: an Entra token with the four scopes in [livy-api.md](../../wiki/livy-api.md); never print or log it. A `fab` token fails on OneLake reads
- Always delete the session, in a `finally` block in automation. Idle sessions burn CUs; Learn gives a 20 minute inactivity limit
- Prefer a batch (`/batches`, file in OneLake, poll to `success`, `dead` or `killed`) for unattended work; use a session for interactive multi-statement work
- A statement reports its own outcome in `output.status`. A notebook run by `fab job run` does not: `Completed` can hide a caught exception, so read its exit value (`fabric-cli` `notebooks.md`, `scripts/run_notebook_checked.py`)
- Choosing: read-only exploration, use DuckDB (`using-duckdb`); scheduled ETL, a notebook with `fab job run`; ephemeral transform or orchestrator-driven compute, Livy

For a persistent notebook use `fab import` or the `fabric-cli` plugin’s `scripts/deploy_notebook.py`.

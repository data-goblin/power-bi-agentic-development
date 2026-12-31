---
name: fabric-cli
description: Use fab or fab api for Fabric workspaces, cloud items, permissions, jobs, OneLake and deployment pipelines. Estimate CU cost before a capacity-consuming operation.
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: "bash ${CLAUDE_SKILL_DIR}/hooks/fab-guard.sh"
---

# Fabric CLI (`fab`)

## Rules

- Run `fab auth status` first; if unauthenticated, ask the user to run `fab auth login`
- Check `fab <command> --help` for flags. Use `fab desc .<ItemType>` to list supported commands and `fab desc .x` to discover valid types.
- Ask when a workspace or item name is unclear, then confirm with `fab exists` or `fab ls`
- Never move, delete, rename, assign or change properties without the user's explicit direction. A command blocked by permissions is a stop sign, not something to route around
- CU gate: before anything that consumes capacity (creating items, running notebooks, pipelines or refreshes, large queries, Copilot, scheduled work, preview items such as Plan, Ontology, Graph), estimate the CU-hours and the effect on the capacity. Get explicit approval when the charge is flat or per session, exceeds a quarter of the capacity's daily CU-hours, recurs, cannot be estimated, or the capacity already throttles. Naming a feature is not consent to its cost. Method: [capacity-cost.md](./references/capacity-cost.md)
- `-f` skips prompts that would hang a non-interactive run (`get -q definition`, `export`, `import`, `cp`, `rm`, `assign`, `mv`). Ask the user first when sensitivity labels are in play: `-f` exports without the label
- `fab rm` on a report or semantic model is permanent. Lakehouses, notebooks, warehouses and other [supported types](./references/commands.md) can be recovered for 3 days by default, unless an admin turned item recovery off; `rm --hard` (items only) is always permanent. Confirm the exact path with the user first
- `fab acl set` and `rm` work on workspaces, connections and gateways only. `acl ls` and `get` also read most items and OneLake paths, but an item needs a Fabric administrator, and a SemanticModel returns `[UnsupportedCommand]`. `acl set -I` takes an Entra objectId, not a UPN (`acl rm` accepts a UPN); workspace roles are Admin, Member, Contributor, Viewer; there is no `Read` role. Item sharing goes through the REST API ([permissions.md](./references/permissions.md))
- `fab api -q` queries the envelope `{status_code, text}` (start with `text.`); `fab get -q` queries the item. `fab api` has no `-o`
- `fab export` does not create parent directories; `mkdir -p` the target first or it fails with `[InvalidPath]`
- While the skill is active, `hooks/fab-guard.sh` checks tenant changes and capacity use. It requires `jq`.

## Versions

Check `fab --version` against the [release notes](https://microsoft.github.io/fabric-cli/release-notes). For a new installation use `uv tool install ms-fabric-cli` with user approval. Fabric CLI supports Pro, PPU and Fabric accounts. Individual operations can require capacity.

Version floor (feature: minimum fab version):

```yaml
bulk-export, deploy --bulk_publish, job id as a structured field of job run and job start: 1.7.0
Ontology and GraphModel items, fab auth login --azure-cli: 1.8.0
Plan, OrgApp, OrgAppAudience, WarehouseSnapshot items: 1.9.0
--json shorthand, job start --wait/--timeout/--polling_interval: 1.9.0
```

If an item type is missing, check the installed version and spelling before proposing an upgrade.

## Paths, auth, output

- Paths: `"Workspace Name.Workspace/Item Name.ItemType"`; quote them when they hold spaces or punctuation. Lakehouse data: `ws.Workspace/LH.Lakehouse/Tables/<schema>/<table>` and `.../Files/<file>`. Capacities: `fab ls .capacities` (names end in `.Capacity`)
- `--output_format json` (shorthand `--json`) works on every command and wraps the result in `{status, command, result.data}`
- API audiences (`fab api -A`): `fabric` (default), `powerbi`, `storage`, `azure`. Power BI endpoints (`groups/<ws>/datasets/...`, `admin/capacities`) need `-A powerbi`
- `fab get ".capacities/<name>.Capacity" -q properties.state` prints `Active` or `Paused` followed by `\r`; strip it before comparing. `fab ls .capacities -l` shows `Inactive` for a paused one

## Task map

```yaml
find an item across workspaces: fab find 'sales' -P type=Report -l        # governance fields: scripts/search_across_workspaces.py
inspect an item: fab get "ws.Workspace/Model.SemanticModel" -q definition -f
list data: fab ls "ws.Workspace/LH.Lakehouse/Tables"; fab table schema "<path>"
query data: scripts below (they resolve ids, hosts and auth); route priority in querying-data.md
refresh a model: fab api -A powerbi "groups/<ws-id>/datasets/<model-id>/refreshes" -X post -i '{"type":"Full"}'
run a notebook or pipeline: fab job run | fab job start --wait; check the real outcome (see Service behaviour)
export/import: fab export | fab import | fab cp; whole workspace with folders: fab bulk-export "ws.Workspace" -o ./out --recursive
promote dev to prod: deployment-pipelines.md (pipelines API, or the config-file deploy subcommand)
service principal for automation: service-principals.md
```

## Service behaviour

- A job `Completed` only means the process finished. A notebook can catch its own exception and exit a failure payload; read the exit value or run `scripts/run_notebook_checked.py` ([notebooks.md](./references/notebooks.md))
- Definition writes can return 202. Follow `Retry-After` and check the final status. For notebooks see [import and deployment](references/import-download-deploy.md).
- `fab ls` browses workspaces, items and lakehouse or warehouse data; on other items read the definition with `fab get`
- `fab api` is for operations no command covers. Admin endpoints need the admin role; admin writes: 25 per minute, honour `Retry-After` on 429, print the exact command and wait for approval
- Never put a secret in an argument, file or echoed variable; see [service-principals.md](./references/service-principals.md) and [fab-vs-az.md](./references/fab-vs-az.md)
- Spark runtime: 2.0 is GA (Spark 4.1, Python 3.13); 1.3 is end-of-support-announced; 1.2 is retired

## Scripts

Run with `uv run ${CLAUDE_SKILL_DIR}/scripts/<name>.py --help`; they reuse `fab` and `az login`. Usage: [scripts/README.md](./scripts/README.md).

```yaml
execute_dax.py: DAX against a semantic model (table, csv, json)
query_sql_endpoint.py: T-SQL on a lakehouse SQL endpoint, warehouse or SQL database via sqlcmd
query_sql_mcp.py: the same over the hosted Fabric SQL endpoint with a bearer token; not exercised in this audit
query_lakehouse_duckdb.py: Delta over OneLake with DuckDB (needs the duckdb CLI)
create_direct_lake_model.py: Direct Lake model from lakehouse tables
get_semantic_model_ai_metadata.py: AI instructions and schema of a model
get-downstream-reports.py: reports bound to a model, no admin needed
search_across_workspaces.py: last visit, refresh, owner, storage mode, capacity SKU across workspaces
download_workspace.py: full workspace with item definitions and lakehouse files
run_notebook_checked.py: run a notebook and verify its exit value
deploy_notebook.py: create or update a notebook definition with tight LRO polling
task_flow.py: workspace task flows through internal endpoints (no public API)
```

## References

```yaml
capacity-cost.md: SKU budgets, smoothing, throttling, carry forward, known flat charges
commands.md: rm recovery, shortcuts, config keys, labels, auth modes
admin.md: admin REST, tenant settings, overrides (tenant audits: fabric-admin plugin)
permissions.md: workspace roles, item sharing through REST, ACL exposure audits
notebooks.md: job runs, exit value, scheduling, Livy and kernels
semantic-models.md: refresh, enhanced refresh, storage mode, rebinding
reports.md: export, import, rebinding a thin report
deployment-pipelines.md: pipelines API, deploy subcommand, bulk-export
import-download-deploy.md: export, import, copy, PBIP round trips
querying-data.md: DAX, T-SQL, DuckDB route priority and OneLake paths
lakehouses.md, warehouses.md, sql-databases.md: item-specific gotchas
fab-api.md: capacities, domains and other REST patterns
service-principals.md: SPN setup and authenticating fab as one
fab-vs-az.md: when az CLI is the right tool
```

Wiki pages (Learn links plus gotchas): [workspaces](../../wiki/workspaces.md), [folders](../../wiki/folders.md), [tags](../../wiki/tags.md), [connections](../../wiki/connections.md), [gateways](../../wiki/gateways.md), [dataflows](../../wiki/dataflows.md), [paginated reports](../../wiki/paginated-reports.md), [dashboards](../../wiki/dashboards.md), [org apps](../../wiki/org-apps.md), [scorecards](../../wiki/scorecards.md).

Docs: https://microsoft.github.io/fabric-cli/ | https://learn.microsoft.com/en-us/rest/api/fabric/articles/ | https://learn.microsoft.com/en-us/rest/api/power-bi/

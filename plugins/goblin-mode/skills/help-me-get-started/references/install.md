# Set up agentic Power BI and Fabric development

Confirm the operating system, whether Desktop runs locally and which plugins the task needs. Check existing tools first. Ask before installing missing prerequisites. Authenticate only the required services, then verify the setup.

## The base layer (everyone)

Install once regardless of which plugins follow. Details and commands: `foundation.md`.

```
marketplace       claude plugin marketplace add (the agent itself is already running)
uv                Python tool installer and runner; how most CLIs here install
git               required; on Windows also enable long paths (repo has long TMDL paths)
python 3.10+      helper scripts run under uv, which can provide Python
shared CLIs       jq (nearly every hook + script), plus gh and ripgrep where noted
```

## Plugin to tool map

Windows-only tools require a Windows host or VM. Prefer `te` for model changes, then a modeling MCP server. Use `connect-pbid` for live Desktop access and traces.

```yaml
tabular-editor:
  needs: [te CLI]
  windows-only: [TabularEditor.exe (TE2)]        # Mac: Windows VM only
  install: models.md

pbi-desktop:
  needs: [Power BI Desktop, PowerShell, NuGet CLI, TOM + ADOMD.NET NuGet packages, jq]
  optional: [.NET 10 SDK (daxlib model ops), gh (daxlib registry), Parallels Desktop (Mac -> Windows VM)]
  note: Windows-only, runs against a live local model; good for querying and tracing
  install: models.md

pbip:
  needs: [pbir CLI, jq, te CLI for the TMDL hook]
  install: [reports-and-visuals.md, models.md]

semantic-models:
  needs: [te CLI, fab (Fabric CLI), az (Azure CLI)]   # te is the primary path for every model change
  optional: [pbir CLI (rename propagation), Power BI Authoring MCP server (hosted for models in Fabric; the local server does not run on macOS), connect-pbid/TOM (fallback)]
  python: [requests, azure-identity, pyarrow]    # auto-installed via uv run --with
  install: models.md   # te + local model tools; fab/az live in fabric.md

reports:
  needs: [pbir CLI, fab, az, jq]
  optional: [DAX Studio or Power BI Desktop (local thick-report DAX via ADOMD.NET), gh, Chrome MCP (Mac verify)]
  python: [requests]
  install: reports-and-visuals.md

custom-visuals:
  by-skill:
    deneb-visuals: [pbir CLI]
    powerbi-custom-visuals: [Node.js 20.19+, pbiviz (powerbi-visuals-tools)]
    script-visuals:
      needs: [pbir CLI]
      pythonVisual: [Python 3.11 runtime + matplotlib/seaborn locally]
      scriptVisual: [R runtime (4.3.3 matches the Service)]
    svg-visuals: [pbir CLI, optional daxlib packages for model UDFs]
  install: reports-and-visuals.md

paginated-reports:
  needs: [az, curl, jq, python3]
  optional: [Power BI Report Builder (Windows GUI), Power BI Report Server (local render)]
  capacity: export needs Premium / Embedded / Fabric capacity; with Pro or PPU you can view reports on shared
  install: reports-and-visuals.md

fabric-cli:
  needs: [fab (Fabric CLI), az (Azure CLI)]
  optional: [DuckDB (lakehouse queries), sqlcmd (SQL endpoint), nb (notebooks), az microsoft-fabric extension]
  mcp: [fabric-sql (optional, register yourself; needs FABRIC_PBI_TOKEN)]
  install: fabric.md

databricks-cli:
  needs: [Databricks CLI]                          # the plugin ships only a pane (mod); it parses `databricks` calls
  install: https://docs.databricks.com/aws/en/dev-tools/cli/install

fabric-data-app:
  needs: [Node.js, rayfin (npx rayfin)]            # Fabric Apps is in preview; the plugin ships only a pane
  install: https://learn.microsoft.com/en-us/fabric/apps/cli-reference

goblin-mode:
  needs: []                                        # this plugin: onboarding and setup audit; nothing to install

fabric-admin:
  needs: [fab (admin account), az (with Graph permissions)]
  requires: fabric-cli plugin installed
  python: [pyyaml, reportlab]                     # pinned in the scripts' PEP 723 headers; uv run resolves them
  install: fabric.md

etl:
  needs: [fab, az, DuckDB (2.0 reads and can append to Delta)]
  capacity: Spark/Livy needs Fabric capacity (F SKU or trial) + a lakehouse + an Entra token with the Lakehouse and Code.Access scopes
  install: fabric.md
```

## Installation instructions

- [Foundation](foundation.md) for shared tools and Windows long paths
- [Fabric](fabric.md) for cloud authentication, SQL and OneLake
- [Models](models.md) for Tabular Editor and Windows Desktop tools
- [Reports and visuals](reports-and-visuals.md) for PBIR, custom visuals and RDL

## Authentication summary

Most cloud tools authenticate independently even when they share an identity, so log in to each one you installed. Full commands live in the reference files; this is the checklist.

```
pbir auth login         Fabric access for thin reports and workspace operations
fab auth login          Fabric CLI; check with `fab auth status`. Works on Pro, PPU, or Fabric
az login                Azure CLI; underpins tokens for DuckDB, sqlcmd, Livy, pbir usage, lineage
te auth login           Tabular Editor CLI; browser login cached. CI uses --auth env + SPN vars
FABRIC_PBI_TOKEN        env var for the fabric-sql MCP; export a bearer token before launching
                        the agent (OAuth over /mcp does not work). Expires ~1h; re-export + restart
```

Cloud model deploy/refresh and XMLA write need a capable SKU (Premium, PPU, Fabric, or Trial). The Fabric CLI itself and read paths work on plain Pro.

## Verification pass

Run the checks for the tools that were installed. A missing or erroring command is where setup broke.

```bash
# Base layer
claude --version            # or: copilot --version
uv --version
git --version
python3 --version

# Cloud / Fabric
fab --version && fab auth status
az version && az account show

# Semantic models
te --version && te auth status

# Reports / visuals
pbir --version
pbir auth status
node --version

# Data / query (fabric-cli, etl)
duckdb --version
sqlcmd --version

# Shared / local-model helpers
jq --version
gh --version                # optional
dotnet --version            # if daxlib model ops are used (pbi-desktop)
pwsh --version              # PowerShell 7, or use Windows PowerShell for connect-pbid
```

On Windows, also confirm long paths are enabled if `git clone` of the marketplace failed:

```powershell
git config --system --get core.longpaths     # should print: true
```

Ask before installing a missing tool. If a cloud command errors on auth, re-run the matching login from the authentication summary.

---
name: lineage-analysis
description: Find downstream Power BI reports across Fabric workspaces before a semantic model rename or deletion. Use te deps for dependencies within the model.
---

# Downstream consumers of a semantic model

Run before a breaking change. Use `te deps` for model-internal references. The `fab api` query runs against the response envelope, so start with `text.`.

```bash
MODEL_ID=$(fab get "Workspace.Workspace/Model.SemanticModel" -q "id" | tr -d '"')
fab api -A powerbi "groups" -q "text.value[].id"
fab api -A powerbi "groups/<workspaceId>/reports" -q "text.value[?datasetId=='$MODEL_ID'].{name:name,id:id,type:reportType}"
```

Loop the reports call over every workspace you can read. Reports in unreadable workspaces do not show. Learn documents a `format` field on each report (`PBIR`, `PBIRLegacy`, or `RDL` for paginated reports), but the API can leave it out, depending on the call and your permissions. When it is missing, read the item definition format or use `pbir` on the report.

With a tenant admin token, use the scanner API instead: `fab api -A powerbi -X post "admin/workspaces/getInfo?lineage=true&datasourceDetails=true" -i body.json`, then poll `admin/workspaces/scanStatus/{scanId}` and read `admin/workspaces/scanResult/{scanId}`.

Not covered by the report scan, so say so in the answer: Excel live connections, composite models built on this model, notebooks (sempy), data agents, paginated reports, dataflows, XMLA clients. The lineage view in the service shows more item types.

Sources: https://learn.microsoft.com/en-us/rest/api/power-bi/reports/get-reports-in-group ; https://learn.microsoft.com/en-us/rest/api/power-bi/admin/workspace-info-post-workspace-info

---
title: Publishing an RDL and exporting it to confirm it renders
summary: The Imports API upload, the three-step export-to-file flow, item-type strings and the Fabric item definition.
kind: recipe
status: current
sources:
  - url: https://learn.microsoft.com/en-us/power-bi/paginated-reports/paginated-reports-save-to-power-bi-service
  - url: https://learn.microsoft.com/en-us/rest/api/power-bi/imports/post-import-in-group
  - url: https://learn.microsoft.com/en-us/rest/api/fabric/articles/item-management/definitions/paginatedreport-definition
  - url: https://learn.microsoft.com/en-us/rest/api/fabric/paginatedreport/items/create-paginated-report
  - url: https://learn.microsoft.com/en-us/rest/api/power-bi/reports/export-to-file-in-group
last_updated: 2026-12-31
last_verified: 2026-12-31
review_cadence_days: 90
skills: [paginated-reports/paginated-report]
---

# Publishing an RDL and exporting it to confirm it renders

The scripts `publish_rdl.sh` and `export_rdl.sh` (`.ps1` twins for Windows) in `skills/paginated-report/scripts/` wrap the calls below. They need `curl`, `jq` and either `$PBI_TOKEN` or the `az` CLI to mint one; the token is never written to disk.

## Upload ([Imports API](https://learn.microsoft.com/en-us/rest/api/power-bi/imports/post-import-in-group))

```bash
publish_rdl.sh Report.rdl <workspaceId> [Overwrite|Abort] [displayName]
```

```yaml
endpoint: multipart POST to the Imports API, not the Fabric Items API (fab api cannot send the multipart body)
datasetDisplayName: must end in .rdl
nameConflict: Abort or Overwrite only; Overwrite on a report that does not exist returns 404 and Abort on an existing name errors, so the script detects which one applies
size: 20 MB maximum per .rdl; larger files usually carry big embedded images, so use external images or shrink them
completion: asynchronous; poll the import until Succeeded or Failed
after_publish: Azure SQL needs its authentication type and credentials set in the report's data source settings (More options, Manage); on-premises sources need a gateway bound; a PBIDATASET source with ClaimsToken needs nothing
capacity: people with Pro or PPU can view the report in a workspace on shared capacity; people with a free license need Fabric F64 or higher or Premium P1 or higher; the export API below needs Premium, Embedded or Fabric capacity
```

## Export ([export-to-file](https://learn.microsoft.com/en-us/rest/api/power-bi/reports/export-to-file-in-group))

```bash
export_rdl.sh <reportId> <workspaceId> [format] [outfile]
```

```yaml
step_1: POST .../ExportTo
step_2: poll GET .../exports/{id} until Succeeded (the status URL is the export resource itself, not .../exports/{id}/status)
step_3: GET .../exports/{id}/file
export_id: opaque base64; URL-encode it into the path
parameters: PBI_PARAMS holds a JSON array of report parameters
```

Limits per [Learn](https://learn.microsoft.com/en-us/power-bi/developer/embedded/export-paginated-report):

```yaml
ppu: one request in a five-minute window, then 429
requests: 250 per minute, or 25 per minute with a service principal profile
concurrent_renders: 250
export_time: 60 minutes, the life of the access token
file_url: available for 24 hours
```

A non-empty PDF is the pass condition: check the file size, and `pdftotext file.pdf - | wc -w` greater than zero when poppler is installed.

## Item types

```yaml
path_extension: .PaginatedReport
Power BI REST reportType: PaginatedReport
Power BI REST format: RDL
Fabric Items API type: PaginatedReport
```

## Fabric item definition

A Fabric paginated report definition has the format `PaginatedReportDefinition`: one required part `<reportName>.rdl`, Base64-encoded, whose name must match the display name, and an optional `.platform` part that the service usually generates. The Fabric Items API creates a paginated report with a definition payload ([Create Paginated Report](https://learn.microsoft.com/en-us/rest/api/fabric/paginatedreport/items/create-paginated-report), [definition](https://learn.microsoft.com/en-us/rest/api/fabric/articles/item-management/definitions/paginatedreport-definition)). Learn does not describe the folder a Git-synced workspace writes for the item, so round-trip it in a test workspace before relying on a layout.

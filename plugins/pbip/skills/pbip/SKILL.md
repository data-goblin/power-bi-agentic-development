---
name: pbip
description: Diagnose Power BI Project files and Desktop reload failures. Use for .pbip, .pbism, .platform, definition.pbir, byPath vs byConnection, PBIX conversion, project forks and validation.
---

# PBIP projects

Learn: [PBIP overview](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-overview), [semantic model folder](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-dataset), [report folder](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-report), [external editing](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-external-editing). This skill holds the gotchas and the validators. Semantic model edits go through `te` (tmdl skill), report edits through `pbir` (pbir-cli skill); `pbir-format` is read-only context.

## Rules

- A PBIX cannot be converted by script. Only Desktop, File > Save as > Power BI Project, converts it. Do not unzip a PBIX or rebuild PBIR from it; ask for a PBIP source instead
- Page, visual and bookmark folder names must be letters, digits, underscore or hyphen; the schemas limit the `name` of pages and visuals to 50 characters. Desktop silently ignores anything else: no error, the page just vanishes. `pbir mv` renames a page's display name or a visual's title and leaves the folder alone. To fix a bad folder name, rename the folder to a valid one, keep `name`, `pageOrder` and the other references in step, then run `scripts/validate_pbip.py`
- `definition.pbir` `byConnection` only reaches a Fabric-hosted semantic model. For any other Analysis Services model use `byPath` to a semantic model folder that holds `modelReference.json` (schema `fabric/item/semanticModel/modelReference`)
- Desktop August 2026 or later detects saved external edits and shows an [Apply external changes](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-external-editing) banner; an older Desktop needs a close and reopen. Save in Desktop before you edit files: applying overwrites its unsaved changes. Renaming a PBIR folder still needs a restart
- External changes are not supported in `report.json` (PBIR-Legacy), `mobileState.json`, `semanticModelDiagramLayout.json` and `diagramLayout.json`. `cache.abf` is never reloaded
- On a composite or Direct Lake model, editing a synced object needs `changedProperty` entries and the `PBI_RemovedChildren` annotation in TMDL
- PBIR is the default and generally available; Desktop and the service convert PBIR-Legacy (`report.json` at the report root) to PBIR when someone edits and saves the report. Desktop keeps a backup for 30 days, the service for 28 days (Report settings, Restore as PBIR-Legacy). Sensitivity labels, report linguistic schema and saving to OneDrive or SharePoint are not supported in a PBIP
- `pagesMetadata` 1.1.0: `pageOrder` entries without a folder are ignored, folders missing from `pageOrder` are appended, an invalid `activePageName` is a non-blocking error Desktop fixes, and `landingPageName` beats `activePageName`
- UTF-8 without BOM everywhere. Windows path limit is 260 characters, so keep project roots short (page and visual folders are 20-character ids by default)
- Rename cascade: `te mv --save` on the model, then `pbir fields replace` or `pbir fields replace-table` per report, then validate both sides. By hand-search only what those tools skip: [rename gaps](../../wiki/pbip-rename-gaps.md)

## Validate

```bash
te validate --model <Name>.SemanticModel --errors-only --non-interactive
pbir validate <Name>.Report --fields --strict
python3 scripts/validate_pbip.py <project folder> --no-pbir-cli
```

- `te validate` takes the `.SemanticModel` folder (needs `definition.pbism`) or its `definition` folder
- `pbir validate` checks schemas, required fields and (with `--fields`) that every field exists in a local `byPath` model. Treat schema errors confined to `.pbi/` as per-user state
- `scripts/validate_pbip.py` covers what those two skip: `.pbip`, `.platform`, `byPath` resolution, theme resource files on disk, orphan page folders, page-name rule, `.gitignore`. Exit 0 clean, 1 warnings, 2 errors. `--fix` scaffolds a `.gitignore`
- The pbip hooks run the same tools after each edit; the pbip-validator agent triages the findings of a whole project

## Where things live

```yaml
thick report: .Report + .SemanticModel in one project, definition.pbir byPath
thin report: .Report only, definition.pbir byConnection (Fabric model)
.pbip: optional entry point; definition.pbir opens directly
DAXQueries/: in .SemanticModel (DAX query view, [Learn](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-dataset)); search it on renames
TMDLScripts/: in .SemanticModel
.gitignore: **/.pbi/localSettings.json and **/.pbi/cache.abf
fork a project: rename folders and .pbip, fix byPath, set displayName and a new logicalId in each .platform
```

## Wiki

- [Entry files with schema-checked examples](../../wiki/pbip-entry-files.md): `.pbip`, `.platform` 2.1.0, `definition.pbir`, `definition.pbism`
- [Rename cascade gaps](../../wiki/pbip-rename-gaps.md)
- [The Copilot folder](../../wiki/pbip-copilot-folder.md)

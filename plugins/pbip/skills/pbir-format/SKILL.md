---
name: pbir-format
description: Interpret PBIR schemas and diagnose visual.json, page.json, report.json or reportExtensions.json. Use for literal encoding, filter enums, theme precedence and missing visuals. Read only.
---

# PBIR format

Learn: [PBIR report folder](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-report). Schemas: [microsoft/json-schemas](https://github.com/microsoft/json-schemas/tree/main/fabric/item/report/definition).

## Rules

- Change a report only through `pbir` (pbir-cli skill). Do not hand-edit, text-replace or script writes to PBIR JSON. If `pbir` has no command for a change, say so instead of writing raw JSON
- Inspect objects, properties and enums with `pbir schema describe <visual type> [object]`. Use `pbir schema roles <type>` for data roles and `pbir --output-format pbir get <path>` for the JSON of one object
- Real, Desktop-written visual.json files for every common visual type are in `examples/visuals/` (index: `examples/visuals/__index.md`), and a whole report in `examples/K201-MonthSlicer.Report`. Copy a property's shape from there
- PBIR is the default and generally available format. `report.json` at the report root (and `mobileState.json`) is PBIR-Legacy: Desktop and the service convert it when someone edits and saves the report; do not convert by script
- Valid JSON is not rendering JSON. A visual can pass `pbir validate` and still show nothing (field missing in the model, container too small, query timeout). Check rendering in Desktop or the service, or ask
- Names: page, visual and bookmark folder names and `name` values are letters, digits, underscore or hyphen, at most 50 characters. Anything else is silently ignored by Desktop (see the pbip skill)
- `$schema` URLs: keep one report's schemas as a matched set; versions move together ([schema map](../../wiki/pbir-schema-map.md)). Do not upgrade one file by hand

## Surprises worth knowing

- Every property value is `{"expr": {...}}`. A `Literal.Value` is a string that carries its type: `"'text'"`, `"50D"`, `"8L"`, `"true"`, `"null"`, `"'#1971c2'"`. The D versus L suffix is property specific, so copy it from a real file ([literals](../../wiki/pbir-expression-values.md))
- `objects` formats a visual's content; `visualContainerObjects` formats the container (title, background, border, tooltip, altText). Unknown names in `visualContainerObjects` are ignored without an error; `pbir validate --semantic` checks them
- Formatting cascade, weakest to strongest: defaults, theme wildcards, theme visual-type entries, `visual.json` ([cascade](../../wiki/pbir-theme-cascade.md)). Put shared formatting in the theme
- `pages.json`: `pageOrder` entries without a page are ignored; `landingPageName` beats `activePageName`
- `definition.pbir` is `byPath` (local model folder) or `byConnection` (Fabric-hosted model only); see [entry files](../../wiki/pbip-entry-files.md)
- Phone layout is per visual in `mobile.json` under PBIR; `mobileState.json` is Legacy only
- Extension measures and visual calculations live in `reportExtensions.json` (schema `reportExtension` 1.0.0); a report-level measure is not in the model, so `te` will not see it

## Layout

```dirtree
Report.Report/
  definition.pbir               model binding
  definition/
    version.json, report.json, reportExtensions.json
    pages/pages.json, pages/<name>/page.json, pages/<name>/visuals/<name>/visual.json (+ mobile.json)
    bookmarks/bookmarks.json, bookmarks/<id>.bookmark.json
  StaticResources/RegisteredResources/   custom themes and images
  StaticResources/SharedResources/BaseThemes/
```

Run `pbir validate <Name>.Report --fields --strict --semantic` for model bindings and visual object names. Verify the render separately.

## Wiki

- [Schema map and limits](../../wiki/pbir-schema-map.md)
- [Literals and enum codes](../../wiki/pbir-expression-values.md)
- [Filters](../../wiki/pbir-filters.md)
- [page.json](../../wiki/pbir-page-json.md)
- [Theme cascade](../../wiki/pbir-theme-cascade.md)

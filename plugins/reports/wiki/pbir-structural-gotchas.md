---
title: pbir bookmarks, filters, reference lines and error bars
summary: "Behaviours of the structural pbir commands that help text leaves out: bookmark scopes, filter type changes, non-idempotent adds."
kind: gotcha
status: current
sources:
  - url: https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-bookmarks
  - url: https://learn.microsoft.com/en-us/power-bi/create-reports/power-bi-report-filter-types
tools:
  pbir: 1.0.0
last_updated: 2026-12-22
last_verified: 2026-12-22
review_cadence_days: 90
verified_by:
  - pbir add bookmark --help
  - pbir visuals reference-line add --help
  - pbir visuals error-bars add --help
skills: [reports/pbir-cli]
---

# pbir structural commands: what help text leaves out

## Bookmarks

[Learn: bookmarks](https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-bookmarks). Bookmarks snapshot filter state, visual visibility and page; adding visuals, renaming fields or changing filters can silently break them. Use them only when navigation and slicers cannot do the job, and audit existing ones before changing a report.

```bash
pbir add bookmark "R.Report" "Default View" --no-display
pbir visuals action "R.Report/P.Page/Reset.Visual" --type Bookmark --target "Default View"
```

- `--no-data` skips filter and slicer state; `--no-display` skips visual visibility; `--no-current-page` skips the page. A filter-reset bookmark is Data-scoped, so pass `--no-display`: a Display-scoped one moves, shows and hides visuals unexpectedly
- Power BI fills the captured state when the bookmark is used in the UI; a bookmark created by pbir starts as a shell, so capture the real state in Desktop or the service
- Copying a bookmark to another report keeps `activeSection` page ids and `targetVisualNames` visual ids; update them when the target report's ids differ
- Re-capture after slicers change; a reset button only restores what the bookmark captured

## Filters

[Learn: filter types](https://learn.microsoft.com/en-us/power-bi/create-reports/power-bi-report-filter-types). Each type (Categorical, TopN, Advanced, RelativeDate) has its own JSON structure. `pbir filters set --type TopN` or `--type RelativeDate` rewrites only the type name, so remove the filter and add it again with `pbir add filter --filter-type`. `pbir filters list` has no `-v`; use `pbir --output-format json filters list`.

## Reference lines

`pbir visuals reference-line add` is not idempotent: re-running appends a new entry with a new id, so a retried call duplicates the line. Run `pbir visuals reference-line list` first, or `remove --all` and re-add, or use `pbir batch`. Style the entry afterwards with `pbir set <visual> "y1AxisReferenceLine.id(N).<property>=<value>"`. `--value` takes a number or a typed measure; pbir does not require the measure to be bound to the visual, so check the render.

## Error bars

Bind the series first (`pbir visuals bind <visual> --add "Y:Table.Sales.Measure"`), then `pbir visuals error-bars add <visual> --series Table.Sales.Measure --upper Table.Upper.Measure`; an unbound series errors. Style with `pbir set <visual> "error.field(<queryRef>).<property>=<value>"` using the queryRef the add command prints. `--lower` defaults to the upper bound, which gives bullet markers. Shade properties are not in the `error` schema; they belong to the y1 axis reference line. Removal is idempotent.

## Converting and rebinding

Converting a legacy single-file `report.json` report to PBIR is one-way. Power BI Desktop upgrades it, and `pbir report convert <report> --format pbir --name <new name>` (experimental) writes a converted copy and lists what it lost. `pbir report rebind` to a model with different table or column names breaks bindings: run `pbir validate --fields` afterwards and repair with [the rename cascade](pbir-model-rename-cascade.md).

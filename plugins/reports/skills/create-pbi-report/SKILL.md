---
name: create-pbi-report
description: Create a new Power BI report from a published semantic model with pbir. Use for the initial project, pages and visuals. Use pbir-cli for an existing report.
---

# Creating a Power BI report

## Rules

1. A report needs a **published semantic model** in Fabric or Power BI. A model that exists only in Desktop must be published first.
2. The default page size is 1280x720. Keep the sqlbi theme unless the user requests another. Rename Page 1 and reuse its title textbox (x 20, y 20, 1240x90). Start content at y 120. To omit that title, use `pbir new report --no-title`. Pages added with `pbir add page` have a 480x120 title textbox, so start at y 140 there.
3. **Never guess fields.** `pbir model "R.Report" -d` for the schema and `pbir model "R.Report" -q "EVALUATE VALUES('T'[C])"` for values; role names per visual type from `pbir schema roles <type>`.
4. **Theme first** for static formatting; extension measures returning theme tokens for conditional formatting ([conditional formatting](../../wiki/pbir-conditional-formatting.md)).
5. **Visuals must not overlap and must stay on the canvas**: `pbir add visual` refuses both unless `-f`; confirm with `pbir validate --qa`.
6. **Extension measures** need `-d` and a `-t` table that already exists in the model ([extension measures](../../wiki/pbir-extension-measures.md)).
7. Create the report inside its own project folder, validate after each coherent batch, and **ask before publishing**, to a sandbox workspace first.

## Workflow

1. Confirm the workspace and model. Use `pbir-cli` for paths and command syntax.
2. Agree on the audience, decision per page and KPI baselines. Use `pbi-report-design` to choose a layout. Ask about missing targets before adding measures.
3. **Create.**

   ```bash
   mkdir -p sales-dashboard && cd sales-dashboard
   pbir new report "Sales.Report" -c "Workspace/Model.SemanticModel"
   pbir pages rename "Sales.Report/Page 1.Page" --to "Overview" -f
   pbir add page "Sales.Report/Detail.Page" -n "Detail"
   pbir pages active-page "Sales.Report" "Overview"
   ```

4. **Place visuals** from `pbir get "Sales.Report/Overview.Page.width"` and the page height, not from memory. For a 1280x720 page with a title ending at y 110, a 20 px margin and a 16 px gap, use this layout as a starting point.

   ```yaml
   row 1 (headline numbers): y 120, h 140; four cardVisual, w 298, x 20 / 334 / 648 / 962
   row 2 (trend, split):     y 276, h 200; line chart x 20 w 734; bar chart x 770 w 490
   row 3 (detail):           y 492, h 208; table or matrix x 20 w 1240
   ```

   QA flags `kpi` below 290x200 and `cardVisual` below 290x140, so a KPI with goal and trend line needs a taller row than the numbers above.

   ```bash
   pbir add visual cardVisual "Sales.Report/Overview.Page" --title "Revenue" \
     -d "Data:Sales.Revenue" --x 20 --y 120 --width 298 --height 140
   pbir visuals sort "Sales.Report/Overview.Page/Chart.Visual" -f "Sales.Revenue" -d Descending
   ```

   Set the sort explicitly after binding. Page title names the subject, visual titles name the differentiator; hide redundant subtitles (`pbir visuals subtitle ... --no-show`). A tooltip page is `pbir pages set-tooltip "Sales.Report/Tip.Page"`.
5. **Interactivity.** Apply query reduction when the page has slicers or heavy visuals, wire cross-filter exceptions, prefer a `pageNavigator` visual, build a reset button from a Data-scoped bookmark, collapse near-duplicate visuals with field parameters: [interactivity](../../wiki/report-interactivity.md).
6. **Filters and slicers.** `pbir add filter Date Year -r "Sales.Report" --values 2025` sets a report filter. Use `-p` for page scope or `-v` for visual scope.
7. **Dynamic titles and conditional colour** are extension measures: `SELECTEDVALUE` with a fallback, text and colour measures kept separate, literal title cleared first.
8. **Validate and look.** `pbir validate "Sales.Report" --all`, `pbir bpa run "Sales.Report" --fail-on error`, then render ([render verification](../../wiki/pbir-render-verification.md)): `pbir open "Sales.Report"` for Desktop on Windows, else publish to a sandbox with `pbir publish "Sales.Report" "Sandbox.Workspace/Sales.Report" -o`.

## Tell the user what pbir cannot do

- It works on report metadata only; it cannot drive Power BI Desktop off Windows
- Legacy single-file reports (`report.json`) must be upgraded to PBIR in Desktop first
- It cannot add an AppSource visual without its id; offer a native visual, Deneb or an SVG measure (`custom-visuals` plugin). Do not offer R or Python visuals: they retire in May 2027

## Related skills

- `pbir-cli`, `pbi-report-design`, `modifying-theme-json`
- `custom-visuals` plugin: `deneb-visuals`, `svg-visuals`
- Scoring an agent's report with a gate and a 0-2 rubric in `claude plugin eval`: [wiki/report-eval-gate-and-rubric.md](../../wiki/report-eval-gate-and-rubric.md)

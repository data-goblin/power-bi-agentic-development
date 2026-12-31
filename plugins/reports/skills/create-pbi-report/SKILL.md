---
name: create-pbi-report
description: Create a new Power BI report from a published semantic model with pbir. Use for the initial project, pages and visuals. Use pbir-cli for an existing report.
---

# Creating a Power BI report

## Rules

1. A report needs a **published semantic model** in Fabric or Power BI. A model that exists only in Desktop must be published first.
2. The default page size is 1920x1080. Keep the sqlbi theme unless the user requests another. `pbir new report` and `pbir add page` put a title textbox at x 20, y 20, 1880x90, so start content at y 120. Rename Page 1 and reuse that textbox. To omit the title, pass `--no-title`.
3. **Never guess fields.** `pbir model "R.Report" -d` for the schema and `pbir model "R.Report" -q "EVALUATE VALUES('T'[C])"` for values; role names per visual type from `pbir schema roles <type>`. Field writes take typed references (`Sales.Revenue.Measure`, `Date.Year.Column`).
4. **Theme first** for static formatting; extension measures returning theme tokens for conditional formatting ([conditional formatting](../../wiki/pbir-conditional-formatting.md)).
5. **Visuals must not overlap and must stay on the canvas**: `pbir add visual` refuses both unless `-f`; confirm with `pbir validate --qa`.
6. **Extension measures** take `-d` for the data type and a `-t` table that already exists in the model ([extension measures](../../wiki/pbir-extension-measures.md)).
7. Create the report inside its own project folder, validate after each coherent batch, and **ask before publishing**, to a sandbox workspace first.

## Workflow

1. Confirm the workspace and model. Use `pbir-cli` for paths and command syntax.
2. Agree on the audience, decision per page and KPI baselines. Use `pbi-report-design` to choose a layout. Ask about missing targets before adding measures.
3. **Create.**

   ```bash
   mkdir -p sales-dashboard && cd sales-dashboard
   pbir new report "Sales.Report" -c "Workspace/Model.SemanticModel"
   pbir mv "Sales.Report/Page 1.Page" "Overview"
   pbir add page "Sales.Report" -n "Detail"
   pbir pages active-page "Sales.Report" "Overview"
   ```

4. **Place visuals** from `pbir get "Sales.Report/Overview.Page" -p width -p height`, not from memory. For a 1920x1080 page with a title ending at y 110, a 20 px margin and a 16 px gap, use this layout as a starting point.

   ```yaml
   row 1 (headline numbers): y 120, h 160; four cardVisual, w 458, x 20 / 494 / 968 / 1442
   row 2 (trend, split):     y 296, h 360; line chart x 20 w 1100; bar chart x 1136 w 764
   row 3 (detail):           y 672, h 388; table or matrix x 20 w 1880
   ```

   QA flags `kpi` below 290x200 and `cardVisual` below 290x140, so a KPI with goal and trend line needs a taller row than the numbers above.

   ```bash
   pbir add visual "Sales.Report/Overview.Page" --visual-type cardVisual --name Revenue --title "Revenue" \
     -d "Data:Sales.Revenue.Measure" --x 20 --y 120 --width 458 --height 160
   pbir visuals sort "Sales.Report/Overview.Page/Chart.Visual" -f "Sales.Revenue.Measure" -d Descending
   ```

   Set the sort explicitly after binding. Page title names the subject, visual titles name the differentiator; hide redundant subtitles (`pbir set <visual> subTitle.show=false`). A tooltip page is `pbir pages set-tooltip "Sales.Report/Tip.Page"`.
5. **Interactivity.** Apply query reduction when the page has slicers or heavy visuals, wire cross-filter exceptions, prefer a `pageNavigator` visual, build a reset button from a Data-scoped bookmark, collapse near-duplicate visuals with field parameters: [interactivity](../../wiki/report-interactivity.md).
6. **Filters and slicers.** `pbir add filter "Sales.Report" --field "Date.Year.Column" --values 2025` sets a report filter. Pass a page or visual path instead of the report for that scope.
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

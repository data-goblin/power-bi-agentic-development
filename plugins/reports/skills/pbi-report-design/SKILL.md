---
name: pbi-report-design
description: Choose a Power BI page layout, visual type or KPI comparison. Use for design decisions about spacing, colour, accessibility and phone layouts.
---

# Power BI report design

## Rules

- Use `pbir-cli` for changes. Preserve the user's visual system. Agree on a tone and a recurring element before layout. Record both in the brief and set shared defaults through `modifying-theme-json`.
- Give each page one decision and a title (`pbir add title`). Read `pbir get "R.Report/P.Page.width"` and the height before calculating equal margins and gaps. Place the main result top left and detail below.
- For a KPI, confirm the target, show absolute and percentage gaps, and include a trend. Apply conditional formatting to the gap. See [KPIs and cards](../../wiki/report-kpi-cards.md).
- Use theme sentiment colours with an icon or label. Provide alt text. Check text contrast at 4.5:1 and large text and controls at 3:1 ([Learn](https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-accessibility-creating-reports), [accessibility audit](../../wiki/report-accessibility-audit.md)).
- Pick the [phone subset](../../wiki/report-mobile-layout.md) explicitly with `pbir visuals mobile`. Replace retiring script visuals using the [custom visual guide](../../wiki/report-custom-visual-choice.md).

## Page decisions

- Summary pages show KPIs with one supporting trend. Move detail to drillthrough.
- Monitoring pages put exceptions first. Sort the triage table by severity.
- Exploration pages reserve a consistent filter area next to the main chart.
- Comparison pages use shared axes and an explicit variance across panels.
- Narrative pages use one annotated visual and supporting context.

## Theme decisions

- For executives, use a restrained palette with a single accent. For recurring corporate reports, keep brand and variance conventions.
- For editorial pages, emphasise one finding with a reference line. For technical pages, use dense tables or small multiples and highlight the selected series.
- Repeat the same header, navigation, KPI layout or target line across pages. Set accent order in `dataColors`, shared styles in `visualStyles["*"]["*"]` and status colours in `good`, `bad` and `neutral`.

## Review

Run `pbir validate --qa` and `pbir bpa run`. Verify callouts with `pbir model -q`. Compare the [render](../../wiki/pbir-render-verification.md) with the brief and check spacing, page intent and accessibility. Report each issue with location, severity and fix. Mark visual judgement provisional until you see the render.

See [tables and matrices](../../wiki/report-tables-and-matrices.md), [tooltips and annotations](../../wiki/report-tooltips-and-annotations.md), [filter pane](../../wiki/report-filter-pane.md), [conditional formatting](../../wiki/pbir-conditional-formatting.md) and [interactions](../../wiki/report-interactivity.md).

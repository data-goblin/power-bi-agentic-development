---
name: review-report
description: Audit an existing Power BI report for broken bindings, performance, accessibility or governance. Assess usage, access and retirement of published reports.
---

# Reviewing a Power BI report

## Rules

1. Start with structure, bindings, performance and accessibility. For testing, check tester views. For production, include usage, distribution and exports.
2. Run the local checks first. Run the last two commands only for a published report, after `pbir auth login`.

   ```bash
   pbir validate "R.Report" --all
   pbir --output-format json bpa run "R.Report" --fail-on warning
   pbir ls "R.Report" --tree -v
   pbir usage "R.Report"
   pbir access "R.Report"
   ```

3. Inspect a screenshot before judging layout or readability. Otherwise mark them unverified ([render verification](../../wiki/pbir-render-verification.md)).
4. Exclude developer and service accounts from reach. Views exclude subscriptions. Confirm retirement with the owner ([interpreting usage](../../wiki/report-usage-interpretation.md)).
5. **No fixed thresholds** for "healthy" usage, load time or visual count. They depend on audience and purpose; Learn publishes none. Visual count is a proxy for query cost ([performance audit](../../wiki/report-performance-audit.md)).
6. **Ask before `pbir usage --model`**: it generates a hidden model in the workspace and needs Contributor.
7. **R and Python visuals retire in May 2027** (they stop working in published reports). Report every one found as "replace", never as something to improve; see [custom visual choice](../../wiki/report-custom-visual-choice.md).

## Dimensions

```yaml
usage and adoption:  pbir usage; wiki report-usage-sources, report-usage-interpretation
design and layout:   bpa and validate --qa first; judgement from pbi-report-design
model binding:       validate --fields; thin report vs thick; extension measures used sparingly
performance:         pbir visuals test and visuals query; wiki report-performance-audit
governance:          pbir access; endorsement, label, pipeline, publish to web: wiki report-governance-audit
accessibility:       bpa PBIR_NO_ALT_TEXT, validate --qa; wiki report-accessibility-audit
documentation:       purpose, audience, atypical features, support contact (handover reports)
```

Scope to what the user needs; not every review covers every dimension. If the model is in scope, review it with the `semantic-models` skills in parallel: many report symptoms (slow visuals, blanks, missing fields) start there.

## Findings format

```
REPORT REVIEW: <name>   stage: development | testing | production
USAGE SIGNAL            views 30d, viewers (consumers only), rank, top pages, load P50 / P90 (or "not assessable: <why>")
CRITICAL                broken functionality, security exposure, unused report consuming capacity
HIGH                    performance that hurts users, missing bindings, major design violations
MEDIUM                  inconsistencies, partial accessibility gaps
LOW                     polish
```

Give each finding a path (page and visual) and a command or pattern to fix it. Lead with the most impactful ones.

## Related skills

- `pbir-cli`, `pbi-report-design`, `modifying-theme-json`
- `custom-visuals` plugin: review criteria for Deneb and SVG visuals (`claude plugin install custom-visuals@power-bi-agentic-development`)

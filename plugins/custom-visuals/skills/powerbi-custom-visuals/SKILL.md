---
name: powerbi-custom-visuals
description: Develop, lint, package or certify a reusable Power BI .pbiviz visual with powerbi-visuals-tools. Use for IVisual, capabilities.json, the pbiviz MCP server or AppSource submission.
---

# Power BI custom visuals (pbiviz)

## Rules

- Node 20.19 or later is the floor of `powerbi-visuals-tools` 7.x. Run it as `npx -y powerbi-visuals-tools <command>` or install it globally
- Run the toolchain instead of reciting rules: `pbiviz lint`, `pbiviz package --certification-audit`, and the MCP tools `check_vulnerabilities` and `prepare_certification`. Fix what they print
- Use the bundled MCP server (`.mcp.json` starts `npx -y powerbi-visuals-tools mcp`) for API lookups: `get_available_apis`, `get_best_practices`, `list_visual_info`. Its tool descriptions load with the client
- `pbiviz.json` needs `author` with `name` and `email`; version parts must not have leading zeros ([build gotchas](../../wiki/pbiviz-7-gotchas.md))
- 7.0.0 removed the Node polyfills from webpack: `import crypto from 'crypto'`, `buffer`, `stream` and similar fail. Use the browser API or drop the dependency; do not add polyfill config. More in [pbiviz 7 gotchas](../../wiki/pbiviz-7-gotchas.md)
- Certification: lowercase `certification` branch matching the package, `npm audit` clean at high and moderate, one visual per repository, no network, no minified JavaScript, Rendering Events API implemented; R-based visuals cannot be certified. Full list: [Learn](https://learn.microsoft.com/en-us/power-bi/developer/visuals/power-bi-custom-visuals-certified)
- Run `pbiviz package --certification-fix` only for forbidden calls inside third-party libraries, never for your own code, then update the `npm run package` script so the package hash matches at review

## Choose first

```yaml
deneb-visuals:   one report, declarative Vega spec, no packaging
svg-visuals:     small graphic inside a table or card cell, drawn by a DAX measure
script-visuals:  retiring May 2027; maintain or migrate only
this skill:      reusable, interactive, shareable visual with its own formatting pane, or a replacement for a retiring script visual
```

## Replacing an R or Python visual

Learn names a new SDK visual as one of the three replacements (the others are a built-in visual or a Fabric notebook). Steps:

1. Save the script and its package list
2. `pbiviz new <Name>`, map each `dataset` column to a data role in `capabilities.json`, draw in `update()`
3. Keep it offline and non-minified so it can later be certified; no R-powered visual
4. Replace the visual in the report, then `pbiviz package` and import the `.pbiviz`

Retirement facts and the detection search are in the [script visual retirement page](../../wiki/script-visuals-retirement.md).

## Scaffold and package

- `pbiviz new <Name>` (`-t default|table|slicer|rvisual|rhtml|circlecard`), `pbiviz start`, `pbiviz package`, `pbiviz lint [--fix]`, `pbiviz info`, `pbiviz install-cert`, `pbiviz mcp --init` (writes `.vscode/mcp.json`)
- Do not start from `rvisual` or `rhtml`: R-powered visuals retire in May 2027 and cannot be certified
- `pbiviz.json` can be `pbiviz.js` or `.mjs` since 6.0.0 for generated config; `-f` points at it
- Templates pin `powerbi-visuals-api` 5.11.1; the registry has 5.11.2 (checked 2026-12-31)
- Real source to read before writing from scratch: `microsoft/PowerBI-visuals-sampleBarChart` (certification repo layout) and `microsoft/PowerBI-visuals-circlecard` (tutorial)

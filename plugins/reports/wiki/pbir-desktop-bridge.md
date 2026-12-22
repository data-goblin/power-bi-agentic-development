---
title: pbir Desktop bridge setup and limits
summary: Requirements, commands and failure modes of pbir desktop (refresh and screenshot a report open in Power BI Desktop on Windows).
kind: reference
status: current
sources:
  - url: https://learn.microsoft.com/en-us/power-bi/developer/agentic/power-bi-desktop-bridge-overview
  - url: https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-report
  - url: https://pypi.org/project/pbir-cli/1.0.0/
tools:
  pbir: 1.0.0
last_updated: 2026-12-31
last_verified: 2026-12-31
review_cadence_days: 90
verified_by:
  - pbir desktop screenshot --help
  - pbir desktop refresh --help
skills: [reports/pbir-cli]
---

# pbir Desktop bridge

`pbir desktop` drives a running Power BI Desktop through the [Desktop Bridge](https://learn.microsoft.com/en-us/power-bi/developer/agentic/power-bi-desktop-bridge-overview). Windows only; on macOS and Linux every `pbir desktop` command fails.

## Requirements

- The Desktop setting "Enable external tool access to Power BI Desktop through secure local APIs". It is on by default, under Options, Security, Desktop Bridge. Older Desktop versions list it under Preview features, as `pbir desktop --help` still says; turn it on there and restart Desktop
- The report open as PBIP or PBIR; Desktop in Report view for screenshots

## Commands

```bash
pbir desktop list
pbir desktop refresh "Report.Report" [--model]
pbir desktop screenshot "Report.Report/Page.Page" -o verify.png --scale 2
pbir desktop screenshot "Report.Report" --all --output-dir shots --settle 500
```

- `list` (alias `status`) shows PID, open file, unsaved state and pages; `--pid` targets one instance when the same report is open twice
- `refresh` (alias `reload`) reloads the on-disk definition; `--model` also re-applies the TMDL
- `screenshot` scale is 1 to 3 (default 1); captures follow the canvas zoom, so for pixel checks use `--scale 3` and crop
- `PBIR_DESKTOP_AUTO_REFRESH=1` reloads the canvas after every pbir write to a PBIP project (never a `.pbix`, never over unsaved Desktop edits); off by default

## Limits and failures

- **Themes**: refresh reloads pages and visuals, not StaticResources. pbir itself prints "Theme changes aren't applied by reload; close and reopen the report in Power BI Desktop to pick up theme edits", so close and reopen the file after a theme change
- **Unsaved changes**: `refresh` asks before it drops edits that Desktop holds unsaved (`-f` answers yes). Save in Desktop first; a Desktop save rewrites the whole definition (re-indent, schema bumps, active page), so commit or back up before it
- **PBIX**: Desktop reloads PBIP projects only, so `refresh` refuses a `.pbix`. Close and reopen the file to see an edit
- **Local model queries**: for a thick (`byPath`) report open in Desktop, `pbir model -q` and `-d` use Desktop's local engine through an ADOMD client library; pbir finds one from DAX Studio or Desktop, or set `PBIR_ADOMD_DIR` to the folder holding `Microsoft.AnalysisServices.AdomdClient.dll`
- **"Report view is not active"**: switch the window to Report view and retry
- **Bridge fault after a Desktop upgrade**: pbir tells this apart from a timeout, prints repair guidance (Settings, Apps, Power BI Desktop, Repair) and a distinct diagnostic. Repair Desktop, reopen the report, run `pbir desktop list`; never retry in a loop

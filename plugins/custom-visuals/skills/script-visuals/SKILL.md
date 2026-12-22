---
name: script-visuals
description: Maintain, troubleshoot or migrate Python (pythonVisual, matplotlib, seaborn) and R (scriptVisual, ggplot2) visuals in PBIR reports. Use for blank service renders and the May 2027 retirement, including R-powered AppSource visuals.
---

# R and Python script visuals

## Rules

- Warn before maintenance. In May 2027 the service stops rendering these visuals even in existing reports. Future Desktop releases remove them. Python in Power Query is unaffected.
- For new charts, choose a built-in visual first. Use `deneb-visuals` for statistical charts, `svg-visuals` for small graphics in cells and `powerbi-custom-visuals` for reusable interactive visuals. Move model fitting or forecasts to a Fabric notebook.
- Save the script and package list before replacing a visual. The [retirement guide](../../wiki/script-visuals-retirement.md) covers detection in PBIP. Check R-powered AppSource visuals separately.
- Power BI supplies `dataset` with the original column names. Identical rows collapse unless you bind a unique key. Sort explicitly. The 150,000-row cap applies after grouping.
- The service blocks networking and limits scripts to 60 seconds. Check [input, output and distribution limits](../../wiki/script-visual-dataset-and-limits.md) before publishing. The static image cannot drive cross-filtering or show tooltips.

## Python

Use the [service packages for Python 3.11](https://learn.microsoft.com/en-us/power-bi/connect-data/service-python-packages-support). End with `plt.show()` on the default device. Power BI renders only the last figure.

```bash
pbir visuals bind "Report.Report/Page.Page/PyChart.Visual" --show
pbir visuals python "Report.Report/Page.Page/PyChart.Visual" --script-file chart.py
```

## R

Use the [service packages for R 4.3.3](https://learn.microsoft.com/en-us/power-bi/connect-data/service-r-packages-support). Print ggplot objects explicitly with `print(p)`. For missing labels put `powerbi_rEnableShowText = 1` first. For blank renders check [R service failures](../../wiki/r-visual-service-traps.md), including CJK text, unsupported Time columns and HTML/XML packages.

```bash
pbir visuals bind "Report.Report/Page.Page/RChart.Visual" --show
pbir visuals r "Report.Report/Page.Page/RChart.Visual" --script-file chart.R
```

## Restore a missing visual during maintenance

Use the matching command only when restoring a report that already used script visuals. Check table and field names with `pbir model "Report.Report" -d`, then attach the saved script as above.

```bash
pbir add visual "Report.Report/Page.Page" --visual-type pythonVisual --name PyChart -d "Values:Sales.Date.Column" -d "Values:Sales.Revenue.Measure"
pbir add visual "Report.Report/Page.Page" --visual-type scriptVisual --name RChart -d "Values:Sales.Date.Column" -d "Values:Sales.Revenue.Measure"
```

Run `pbir validate "Report.Report" --all` after any change and check the service render. The optional `reports` plugin includes `python-reviewer` and `r-reviewer`.

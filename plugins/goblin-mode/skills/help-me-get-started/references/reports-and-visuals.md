# Report and visual tools

For `reports`, `custom-visuals`, `paginated-reports`, and the PBIR side of `pbip`. Install the base layer (`references/foundation.md`) first.

## pbir (Power BI report CLI)

Use `uv tool install pbir-cli` and check that `pbir --version` is 1.0.0 or later; the skills use the 1.0 commands. Check the Fabric identity with `pbir auth status` and sign in with `pbir auth login` if needed.

### Desktop bridge and local DAX (Windows)

`pbir desktop list / refresh / screenshot` reload and screenshot the live report canvas. These are Windows-only and need Power BI Desktop with the setting "Enable external tool access to Power BI Desktop through secure local APIs" (Options > Security > Desktop Bridge), which is on by default. Older Desktop versions list it under Preview features; turn it on there and restart Desktop. On macOS/Linux these fail by design; verify instead by publishing to a sandbox (`pbir publish`) and viewing in a browser (Chrome MCP, or Playwright/devtools CLI).

Local thick-report DAX (`pbir model -q`) needs the .NET Framework ADOMD.NET client. `pbir` finds one automatically from an existing DAX Studio or Power BI Desktop install; if none is found, install DAX Studio (Tabular Editor 3's .NET 8 build cannot be loaded for this):

```powershell
# Windows
winget install DaxStudio.DaxStudio
```

Or download from [daxstudio.org](https://daxstudio.org). Override the search with `PBIR_ADOMD_DIR` pointing at a folder containing `Microsoft.AnalysisServices.AdomdClient.dll`. Set `PBIR_DESKTOP_AUTO_REFRESH=1` to fold a refresh into every save.

## Custom visuals: pbiviz + Node

`pbiviz` (the `powerbi-visuals-tools` npm package) scaffolds, builds, packages, and certifies developer visuals. It needs Node.js 20.19+ (install from `references/foundation.md`). Run it without a global install:

```bash
npx -y powerbi-visuals-tools <command>
```

Install the SSL certificate the live preview needs, once:

```bash
pbiviz install-cert
```

Then enable developer-visual mode in Power BI Desktop or the Service. Certification also expects the dev packages (`powerbi-visuals-api`, `-utils-*`, `eslint-plugin-powerbi-visuals`, `typescript`, `eslint`) and a passing `npm install` / `pbiviz package` / `npm audit` / eslint run. The `pbiviz` MCP server config is in `references/fabric.md`.

## Python visuals runtime

For Python in `script-visuals`. On Power BI Desktop, any locally installed package works; there is nothing special to install beyond Python and the libraries you plot with:

```bash
uv pip install matplotlib seaborn pandas numpy
```

The Power BI Service pins exact versions under Python 3.11 (matplotlib 3.8.4, seaborn 0.13.2, and the rest of the scientific stack). plotly, bokeh, and altair are not supported in the Service (networking is blocked). Match your local versions to the Service if you need parity. Reports with Python visuals need Pro/PPU or better in a Fabric-enabled region.

## R visuals runtime

For R in `script-visuals`. R must be installed separately; match R 4.3.3 to mirror the Service, which ships ggplot2 3.5.1 and roughly a thousand CRAN packages.

```bash
# Windows
winget install RProject.R

# macOS
brew install --cask r
```

R visuals run on Pro/PPU or better, and cannot be certified for AppSource.

## SVG measures

Use `pbir dax measures add` for a report-level measure. Only install model UDF packages such as [DaxLib.SVG](https://daxlib.org/package/DaxLib.SVG/) when the chosen measure needs them. See [model tools](models.md).

## Paginated reports (RDL)

The publishing and rendering scripts need `curl`, `jq`, `python3` and an authenticated Azure CLI. Use `az account show` to confirm the account without printing an access token.

The export script needs a workspace on Premium, Embedded, or Fabric capacity, and PPU export-to-file is rate-limited to about one request per five minutes. On shared capacity you can publish a report, and people with Pro or PPU can view it in the service.

Two optional local tools:

```
Power BI Report Builder    Windows GUI for RDL; the plugin edits XML instead, so this is optional
Power BI Report Server     local on-prem render during layout iteration; free Developer/Evaluation
                           editions at microsoft.com/power-platform/products/power-bi/report-server
```

Do not install Report Server without asking the user; production use needs SQL Server Enterprise with Software Assurance, and it cannot use Power BI semantic models as a source.

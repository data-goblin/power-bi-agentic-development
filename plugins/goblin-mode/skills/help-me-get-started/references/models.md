# Semantic model tools

For `tabular-editor`, `pbi-desktop`, `pbip` (TMDL), and `semantic-models`. Some of these are Windows-only; on a Mac they run inside a Windows VM (see the Parallels section at the end and in `references/foundation.md`).

## te (Tabular Editor CLI, cross-platform, preview)

Use the `te-cli` skill’s `references/get-te-cli.md` for installation and platform-specific download checks. `te` 0.8.2.2 stops working after 2027-02-28, and earlier preview builds stop after 2026-12-31. Check the installed build with `te --version`.

For cloud access use `te auth login` and verify with `te auth status`. For unattended runs use `--auth env` with `AZURE_CLIENT_ID`, `AZURE_CLIENT_SECRET` and `AZURE_TENANT_ID`. Deployment and refresh require XMLA write access. For a definition upload without XMLA use `fab import`.

## TabularEditor.exe (TE2, Windows-only)

Free, Windows-only. Used by the `te2-cli` and `c-sharp-scripting` skills for deployment, C# scripting, and BPA in existing Windows pipelines.

```powershell
# Windows: download and extract from releases, or use Chocolatey
choco install tabulareditor2
```

Releases: [github.com/TabularEditor/TabularEditor/releases](https://github.com/TabularEditor/TabularEditor/releases). There is no native macOS build; on a Mac, run it inside a Windows VM. Auth uses Windows integrated auth by default, or a service principal via the same `AZURE_*` env vars, or an MSOLAP connection string.

## Power BI Desktop (Windows-only)

Required by the whole `pbi-desktop` plugin (connect to a live local model) and the local paths of `pbir` and `semantic-models`.

```powershell
# Windows: winget or the Microsoft Store
winget install Microsoft.PowerBI
```

There is no macOS build; on a Mac it runs inside a Windows VM. The Desktop Bridge and `pbir desktop` need the setting "Enable external tool access to Power BI Desktop through secure local APIs" (File > Options and settings > Options > Security > Desktop Bridge). It is on by default. Older Desktop versions list it under Preview features; turn it on there and restart Desktop. DAX UDF / daxlib work upgrades the model compatibility level to 1702+, which is irreversible.

## PowerShell + TOM/ADOMD.NET (the connect-pbid stack)

This stack is a fallback, not a default. The `connect-pbid` skill talks to Power BI Desktop's local Analysis Services instance over the Tabular Object Model (TOM) and ADOMD.NET, from PowerShell. In the model-change cascade it sits third: `te` CLI, then a Power BI Modeling MCP, then this live TOM path, and only then hand-authored TMDL. Install it when you need the local read/trace path, or to make a change when no CLI or MCP is available.

Directly modifying model metadata is not recommended as a habit; prefer the validated tools higher in the cascade. TOM is at least a structured API against the live model, which is why it outranks hand-editing TMDL (raw text surgery, the easiest way to leave the model inconsistent). Whichever fallback you use, capture the result back to source afterward.

The whole stack is Windows (native, or in a Mac's Windows VM).

PowerShell 7, if you want it alongside Windows PowerShell:

```bash
winget install Microsoft.PowerShell     # Windows
brew install powershell                 # macOS (formula; the connect-pbid path still needs the VM)
```

NuGet CLI, then the TOM and ADOMD.NET packages:

```powershell
# Windows: NuGet CLI
winget install Microsoft.NuGet

# Install both packages once (idempotent; DLLs land under lib\net45\)
$pkgDir = "$env:TEMP\tom_nuget"
nuget install Microsoft.AnalysisServices.retail.amd64 -OutputDirectory $pkgDir -ExcludeVersion
nuget install Microsoft.AnalysisServices.AdomdClient.retail.amd64 -OutputDirectory $pkgDir -ExcludeVersion
```

Load the DLLs with `Add-Type -Path`. The connection is `localhost:<port>` only (no auth); the skill discovers the port from `msmdsrv.exe`. If a TOM type is missing (for example `TmdlSerializer`), the `.retail.amd64` package is too old; the newer `Microsoft.AnalysisServices` package has current types.

## .NET SDK (for daxlib model operations)

The `daxlib` model operations in `connect-pbid` run a small .NET console project (`daxlib-tom`), so add/update/remove/installed need a .NET SDK. Use .NET 10 (LTS until November 2028); support for .NET 8 ended on 2026-11-10. Read-only daxlib browsing does not.

```bash
# Windows
winget install Microsoft.DotNet.SDK.10

# macOS (cask; note that daxlib model ops still route through the Windows VM)
brew install --cask dotnet-sdk
```

Verify: `dotnet --version` (expect 10.x). Official downloads: [dotnet.microsoft.com/download/dotnet/10.0](https://dotnet.microsoft.com/en-us/download/dotnet/10.0).

## daxlib (bundled)

The `daxlib` CLI is a bundled bash script in the plugin (`plugins/pbi-desktop/skills/connect-pbid/daxlib.sh`); nothing to install. It browses and installs DAX UDF packages from [daxlib.org](https://daxlib.org). Its prerequisites are `jq`, `bash` 3.2+, optionally `gh` (registry browsing, else `curl`), the .NET 10 SDK for model ops, and Power BI Desktop open.

## TMDL checks

The `pbip` plugin's TMDL hook runs `te validate` on the edited model. Without `te` it says so once per session and lets the edit through; nothing is bundled.

## Mac: running the Windows-only stack in a VM

Power BI Desktop, TE2, NuGet, and the TOM/ADOMD.NET PowerShell path have no macOS builds. On a Mac, the `pbi-desktop` plugin runs them inside a Windows VM through Parallels Desktop and `prlctl`. Expectations:

```
prlctl at /usr/local/bin/prlctl        install Parallels Desktop CLI tools
a licensed Windows VM                   with Power BI Desktop installed and open
shared folders enabled                  so macOS ~ maps to \\Mac\Home\ in the VM
identify the VM                         prlctl list --all  (override with DAXLIB_VM)
generous Bash timeouts                  120000-180000 ms; VM round-trips are slow
```

The skills wrap Windows commands as `prlctl exec <VM> ...` automatically once the VM is detected. Everything cloud-facing (`te`, `fab`, `az`) still runs natively on the Mac; only the local-Desktop stack needs the VM.

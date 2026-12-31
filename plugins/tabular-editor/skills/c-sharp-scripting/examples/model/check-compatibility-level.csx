// Check Model Compatibility Level
// Displays current compatibility level and available upgrade paths
// Author: Kurt Buhler, Data Goblins

// ============================================================================
// GET CURRENT COMPATIBILITY LEVEL
// ============================================================================

var currentLevel = Model.Database.CompatibilityLevel;
var modelName = Model.Database.Name;

// Compatibility level mapping
var levelNames = new Dictionary<int, string>
{
    { 1100, "SQL Server 2012 / Power BI (1100)" },
    { 1103, "SQL Server 2012 SP1 (1103)" },
    { 1200, "SQL Server 2016 / Azure AS (1200)" },
    { 1400, "SQL Server 2017 / Azure AS (1400)" },
    { 1450, "SQL Server 2017 / Azure AS (1450)" },
    { 1455, "SQL Server 2017 / Azure AS (1455)" },
    { 1460, "SQL Server 2017 / Azure AS (1460)" },
    { 1465, "SQL Server 2019 / Azure AS / Power BI (1465)" },
    { 1470, "SQL Server 2019 / Azure AS / Power BI (1470)" },
    { 1500, "SQL Server 2019 / Azure AS / Power BI (1500)" },
    { 1600, "SQL Server 2022 / Azure AS / Power BI (1600)" },
    { 1604, "Power BI / Fabric (1604)" },
    { 1700, "SQL Server 2025 / Azure AS / Power BI (1700)" },
    { 1702, "Power BI / Fabric (1702)" }
};

var levelName = levelNames.ContainsKey(currentLevel)
    ? levelNames[currentLevel]
    : "Level " + currentLevel;

// ============================================================================
// BUILD OUTPUT MESSAGE
// ============================================================================

var message = "MODEL COMPATIBILITY LEVEL\n";
message += "═══════════════════════════════════════════════════════════\n\n";
message += "Model: " + modelName + "\n";
message += "Current Level: " + levelName + "\n\n";

// Show available upgrade paths
message += "AVAILABLE UPGRADE PATHS\n";
message += "───────────────────────────────────────────────────────────\n\n";

var upgradeLevels = levelNames.Keys.Where(l => l > currentLevel).OrderBy(l => l).ToList();

if (upgradeLevels.Count > 0)
{
    foreach (var level in upgradeLevels)
    {
        message += "→ " + levelNames[level] + "\n";
    }

    message += "\n";
    message += "To upgrade, use: set-compatibility-level.csx\n";
    message += "⚠️  WARNING: Compatibility level upgrades are IRREVERSIBLE\n";
}
else
{
    message += "No higher level in the list of this script.\n";
}

// ============================================================================
// SHOW FEATURE INFORMATION
// ============================================================================

message += "\n";
message += "KEY FEATURES BY COMPATIBILITY LEVEL\n";
message += "───────────────────────────────────────────────────────────\n\n";

message += "1500+: Calculation groups\n";
message += "1604+: Direct Lake on OneLake\n";
message += "1702+: DAX user-defined functions\n";

Info(message);

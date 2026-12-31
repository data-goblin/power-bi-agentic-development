// Set Model Compatibility Level
// Upgrades model compatibility level (IRREVERSIBLE - USE WITH CAUTION)
// Author: Kurt Buhler, Data Goblins

// ============================================================================
// CONFIGURATION - Update these values
// ============================================================================

var targetLevel = 1702;  // Target compatibility level

// ⚠️  WARNING: COMPATIBILITY LEVEL UPGRADES ARE IRREVERSIBLE
// Once upgraded, the model cannot be downgraded without recreating it
// Ensure you have a backup before proceeding

// Common levels:
// 1200 = SQL Server 2016 / Azure AS
// 1400 = SQL Server 2017 / Azure AS
// 1465 = SQL Server 2019 / Azure AS / Power BI
// 1500 = SQL Server 2019 / Azure AS / Power BI
// 1600 = SQL Server 2022 / Azure AS / Power BI
// 1604 = Power BI / Fabric (Direct Lake on OneLake)
// 1700 = SQL Server 2025 / Azure AS / Power BI
// 1702 = Power BI / Fabric (DAX user-defined functions)

// ============================================================================
// VALIDATION
// ============================================================================

var currentLevel = Model.Database.CompatibilityLevel;

if (targetLevel <= currentLevel)
{
    Error("Target level (" + targetLevel + ") must be higher than current level (" + currentLevel + ").\n\n" +
          "⚠️  DOWNGRADING IS NOT POSSIBLE - compatibility levels can only be upgraded.");
}

// ============================================================================
// UPGRADE COMPATIBILITY LEVEL
// ============================================================================

var oldLevel = Model.Database.CompatibilityLevel;
Model.Database.CompatibilityLevel = targetLevel;

// ============================================================================
// CONFIRMATION MESSAGE
// ============================================================================

var message = "COMPATIBILITY LEVEL UPGRADED\n";
message += "═══════════════════════════════════════════════════════════\n\n";
message += "Previous Level: " + oldLevel + "\n";
message += "New Level: " + targetLevel + "\n\n";
message += "⚠️  This change is IRREVERSIBLE\n";
message += "⚠️  Save and validate the model carefully\n";
message += "⚠️  Test thoroughly before deploying to production\n\n";
message += "Next steps:\n";
message += "1. Save the model\n";
message += "2. Test all existing functionality\n";
message += "3. Validate DAX expressions\n";
message += "4. Check for any compatibility warnings\n";

Info(message);

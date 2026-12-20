---
name: suggest-rule
description: Suggest BPA rules based on a description or model analysis. Use when creating new Best Practice Analyzer rules for Tabular Editor.
argument-hint: "[description or model path]"
model: sonnet
---

# Suggest a BPA rule

Use `$ARGUMENTS` as a rule description or model path.

1. Read `bpa-rules` and compare existing IDs with `${CLAUDE_PLUGIN_ROOT}/skills/bpa-rules/examples/comprehensive-rules.json`. Check the model for duplicate rules.
2. Inspect the target with `te get <path> --properties`. Choose the narrowest applicable scope and a `PREFIX_DESCRIPTIVE_NAME` ID. Leave `FixExpression` null unless a simple assignment is safe.
3. Run the isolated rule check in `bpa-rules` against a known violation and a compliant object. If no model is available, mark the rule unverified.
4. Return the complete rule JSON, severity rationale and observed `ruleErrors` and `violations`. Do not change the model.

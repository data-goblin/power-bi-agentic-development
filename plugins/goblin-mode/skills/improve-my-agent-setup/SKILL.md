---
name: improve-my-agent-setup
description: Audit an existing coding agent setup with Goblin Mode. Review skills, context, tools, permissions and habits in shallow, deep, ultra or yolo mode. Apply fixes only with consent.
---

# Improve my agent setup

## Rules

- Separate the read-only audit from repairs. Get consent for each fix, installation or schedule. Respect blocked actions.
- Report potential secrets by location and kind only. Never copy values into the report, console or scratch files. Verify a candidate before calling it a leak.
- Base findings on evidence. Record missing signals as unknown. Compare the user's goals with the observed setup before recommending a change.

## Scope

Read [modes](references/modes.md) for interview cadence, effort and tone. Use `$ARGUMENTS` or the user's request. Default to `deep`. Offer a wider scope if needed and wait for agreement.

- `shallow` and `deep` use `--scope=user`. Use `--scope=project` for a single repository.
- `ultra` and `yolo` use `--scope=deep` and sample other project directories. Check the active model and effort first.
- Before `yolo`, explain transcript access and cost. Confirm scope before sampling transcripts. Report patterns only.

## Scan

Run from the target project. Append a project path to override the current Git root.

```bash
python3 "${CLAUDE_SKILL_DIR}/scripts/scan_setup.py" --scope=user
```

- Apply [the rubric](references/dimensions.md) to each theme in scope and [the context review](references/context-review.md) to project memory. Compare declared safety rules with the hooks and permissions that enforce them.
- Check session tools for MCP servers supplied by plugins. The scanner sees configuration files only. Check the active model and effort separately from saved defaults.
- Use `/skill-doctor` for context cost and invocation frequency, `claude plugin eval <plugin-dir>` for comparison with and without a plugin and `claude plugin validate` for manifests. Use `/doctor`, `/usage` and `/insights` for installation and usage evidence.
- Ask about gaps with `AskUserQuestion`. Project counts cannot show which projects shipped. Ask what the user delegates unsupervised, how they review results and which recurring tasks they automate.

## Report and fixes

Write `.claude/scratchpads/setup-audit-<YYYY-MM-DD>.md`.

1. Give the scope and an ASCII snapshot of each theme, reading and verdict (`strong`, `ok` or `weak`).
2. Order findings by impact. Give the observed evidence, consequence, conditions that change the judgement and possible actions. Keep clean themes in the snapshot.
3. Include strengths and interview evidence. Rank the fixes and mark which you can apply now.
4. Offer each change from the [fix catalog](references/fix-catalog.md) separately. After approval, apply it and verify the result.
5. Offer a recurring check with `/schedule`. Suggest daily during an overhaul, weekly by default or every two weeks for a stable setup. Confirm cadence and mode before scheduling.

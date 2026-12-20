---
name: te-cli
description: Use the cross-platform Tabular Editor CLI for command syntax, model connections, staged edits, validation, deployment and CI. Includes te test suites, measure snapshots and model comparisons.
---

# Tabular Editor CLI (`te`)

## Rules

- Run `te --version` and check `te <command> --help` before composing commands. The 0.8.1.1 preview expires on 2026-12-31. See [installation](references/get-te-cli.md) if needed.
- Pass `--model <path>` for local metadata, `-s <server> -d <database>` for a deployed model or `--local` for Desktop on Windows. `te connect` state survives only in the same shell unless you set `TE_SESSION`. Use `--output-format json` for automation.
- For remote access check `te auth status`. Use `te auth login`, managed identity or `--auth env` with `AZURE_CLIENT_*`. Never put credentials in arguments.
- Query execution, refresh, tests and VertiPaq statistics need a live model. For offline size analysis use `te vertipaq --import stats.vpax`.
- Get explicit direction before moving or removing objects, overwriting files or changing remote models. Review the diff before saving. `--force` on edits can persist new DAX errors.

## Inspect and edit

Use the returned `objectPath` verbatim, including quoting for wildcards and reserved names such as `KPIs`. Use `te find` for text matches and `te get` for object properties. Confirm writability and allowed values before setting them.

```bash
te get . --model ./model
te list Measures --paths-only --model ./model
te find "Revenue" --in expressions --model ./model
te get Sales/Revenue --properties --output-format json --model ./model
te set Sales/Revenue -p FormatString="#,0" --model ./model
te set Sales/Revenue -p FormatString="#,0" --model ./model --save
te validate --errors-only --model ./model
te bpa run --fail-on warning --model ./model
```

- Repeat `-p Name=Value` for an atomic edit. Clear with `--unset Name` or `-p Name=null`. Piped input to `-p Name=-` preserves literal text.
- Outside the REPL, edits normally disappear on exit without `--save`. Use `--save-to <path>` for a copy. In `te interactive`, check `interactiveEditMode` before editing. The default stages changes until `save`.
- For bulk logic use `te script --file bulk.csx` or `te macro run "<name>" --on "Sales/Revenue"`. Inspect the diff, then repeat with `--save`. Use `c-sharp-scripting` for script bodies and `bpa-rules` for rule expressions.
- After `te move`, repair external report bindings with `pbir fields replace` and check `pbir validate --fields`. Model validation alone cannot detect broken visuals.

## Deploy and refresh

- Check `te validate` and `te bpa run` after each batch. Both `te save-as` and `te deploy` run BPA by default.
- Preview the TMSL first. Source flags `-s` and `-d` do not select the deploy target. Add `--execute` only after approval. In unattended jobs use `--execute --force --non-interactive` for deploy and refresh.
- After the refresh finishes, run the suite against the deployed model. Use `te2-cli` for an existing TabularEditor.exe pipeline.

```bash
te deploy --model ./model --target-server ws --target-database model
te refresh --type full -s ws -d model
te test run -s ws -d model --ci github
```

## Bundled scripts

- `scripts/manage-ai-metadata.csx` - non-interactive `te script` CRUD for
  semantic model AI instructions (`CustomInstructions`) and AI schema
  (`Entities`) stored in culture linguistic metadata.
- `scripts/edit-ai-instructions-interactive.csx` - TE3 Desktop GUI editor for
  semantic model AI instructions.
- `scripts/edit-ai-schema-interactive.csx` - TE3 Desktop GUI editor for
  semantic model AI schema.
- `scripts/manage-ai-metadata-interactive.csx` - original combined TE3 Desktop
  editor prototype.

## References

Bundled (load as needed):

- `references/get-te-cli.md` - platform downloads and verification limits
- `references/command-reference.md` - object path grammar, global options, all command families, authentication, connections/profiles/sessions
- `references/testing.md` - authoring `.test.yaml` suites (assertions, tolerance, tags, matrix), snapshot regression, A/B compare across workspaces
- `wiki/te-test-reconciliation-suite.md` - a four-test suite that reconciles measures to fact rows, with a failing suite and recorded output: [page](../../wiki/te-test-reconciliation-suite.md)
- `wiki/tmdl-model-ci-workflow.md` - a SHA-pinned GitHub Actions workflow running `te validate`, `te bpa run` and `te test`: [page](../../wiki/tmdl-model-ci-workflow.md)
- `references/dax-test-patterns.md` - what to test: measure contracts (additivity, time shift, blank, safe division, bounds), integrity and schema checks, verified suite examples, CI tagging
- `references/semantic-modeling-practices.md` - model object paths, properties and examples
- `references/workflows.md` - multi-step recipes (table + M partition, format conversions, deploy, refresh, perspectives, translations, incremental refresh, field parameters)
- `references/gotchas.md` - path/property traps, output shapes, behavior traps
- `references/config-cicd-env.md` - config keys, speed knobs, CI/CD pipelines (GitHub Actions, Azure DevOps, Fabric practices), output formats, exit codes, environment variables
- `references/te2-migration.md` - TE2 compatibility and migration checks
- `references/pbir-cli-tandem.md` - using `te` with the `pbir` CLI (rename and refactor propagation, thin reports, validation pairing)
- `references/fabric-cli-tandem.md` - using `te` with the `fab` CLI (export/edit/deploy round-trip, discovery, refresh, promotion)

Authoritative docs:

- Command reference: https://docs.tabulareditor.com/en/features/te-cli/te-cli-commands.html
- Overview: https://docs.tabulareditor.com/en/features/te-cli/te-cli.html
- Authentication: https://docs.tabulareditor.com/en/features/te-cli/te-cli-auth.html
- Automation and structured output: https://docs.tabulareditor.com/en/features/te-cli/te-cli-automation.html
- Findings JSON shape: https://docs.tabulareditor.com/en/features/te-cli/te-cli-findings.html
- CI/CD: https://docs.tabulareditor.com/en/features/te-cli/te-cli-cicd.html
- Known limitations: https://docs.tabulareditor.com/en/features/te-cli/te-cli-limitations.html
- GitHub (issues, releases): https://github.com/TabularEditor/CLI

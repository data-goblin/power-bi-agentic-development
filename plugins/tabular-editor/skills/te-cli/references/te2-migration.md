# Migrating from TE2 (`TabularEditor.exe`) to `te`

Use the `te2-cli` skill for legacy syntax, including the meanings of `-S`, `-F` and `-L` after `-D`. Get the installed mapping with `te util migrate --output-format json` or look up a single switch with `te util migrate -A`. These commands require no model.

The compatibility pipeline runs scripts before schema checks, save, BPA, deploy and TRX output. Check these differences before replacing a step.

**Behavioral differences from TE2**:
- `te deploy` and `te refresh` are dry runs by default: they print the TMSL they would send and change nothing. Pass `--execute` to act; in CI pass `--execute --force` because `--execute` otherwise asks for confirmation.
- `te deploy` and `te save-as` run BPA as a pre-flight gate by default (TE2 did not). `--skip-bpa` to disable, `--fix-bpa` to auto-fix in memory.
- `te script` exits non-zero when a script calls `Error(...)`; TE2 reported success.
- In TE2 compatibility mode a script that throws or does not compile aborts the run, as in TE2: no build output (`-B`/`-F`/`-TMDL`), no BPA, no deploy, no `-T` file, exit 1. Compile errors print `Error <code> on line <n>, col <n>: <message>` on stdout and become `-V`/`-G` annotations pointing at the script line. Each script runs in one update batch, so cascading fix-ups (formula renames) apply when the script ends.
- Scripts see `TECLI` defined and `TE3` undefined, in `te script` and in TE2 compatibility mode; TE2 defined neither.
- All commands support `--output-format json`; `validate`, `bpa run`, `test run` and `query` share one findings JSON shape (see `config-cicd-env.md`).
- No `start /wait` wrapper needed on Windows; it is a normal console binary. Cross-platform, except local SSAS / Power BI Desktop connections (Windows only).

For schema checks, review the scope of `te schemacheck`. It includes M and Direct Lake tables. A legacy Oracle, ODBC or non-SQL-Server OLE DB partition may report `Not checked`.

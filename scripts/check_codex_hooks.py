"""Check that Codex can load the hooks of every plugin.

Codex reads .codex-plugin/plugin.json, else .claude-plugin/plugin.json. It loads the hooks that the manifest
names, else hooks/hooks.json, and rejects a whole hooks file with a top-level key outside description and hooks.

Usage: python3 scripts/check_codex_hooks.py
"""

import json
import pathlib
import re
import sys
from typing import Any

ALLOWED = {"description", "hooks"}
SHARED = ("name", "version", "description")
root = pathlib.Path(__file__).resolve().parent.parent
errors: list[str] = []


def load(path: pathlib.Path) -> dict[str, Any]:
    try:
        value = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as err:
        errors.append(f"{path.relative_to(root)}: {err}")
        return {}
    if not isinstance(value, dict):
        errors.append(f"{path.relative_to(root)}: expected a JSON object")
        return {}
    return value


def scripts(config: dict[str, Any]) -> set[str]:
    return set(re.findall(r"hooks/[\w.-]+\.(?:sh|py|ps1)", json.dumps(config.get("hooks", {}))))


plugins = sorted(path.parent.parent for path in root.glob("plugins/*/.claude-plugin/plugin.json"))
for plugin in plugins:
    claude = load(plugin / ".claude-plugin" / "plugin.json")
    codex_path = plugin / ".codex-plugin" / "plugin.json"
    manifest_path = codex_path if codex_path.is_file() else plugin / ".claude-plugin" / "plugin.json"
    manifest = load(manifest_path)
    label = manifest_path.relative_to(root)
    if codex_path.is_file():
        errors += [
            f"{label}: {key} differs from .claude-plugin/plugin.json"
            for key in SHARED
            if manifest.get(key) != claude.get(key)
        ]

    default = plugin / "hooks" / "hooks.json"
    declared = manifest.get("hooks", "./hooks/hooks.json" if default.is_file() else [])
    configs: list[tuple[str, dict[str, Any]]] = []
    for entry in declared if isinstance(declared, list) else [declared]:
        if isinstance(entry, str):
            path = plugin / entry
            configs.append((str(path.relative_to(root)), load(path)))
        else:
            configs.append((f"{label} hooks", entry))

    for name, config in configs:
        errors += [
            f"{name}: Codex rejects the key `{key}`; add .codex-plugin/plugin.json with its own hooks"
            for key in sorted(config.keys() - ALLOWED)
        ]
    if codex_path.is_file() and default.is_file():
        loaded = {script for _, config in configs for script in scripts(config)}
        errors += [
            f"{label}: Codex does not run {script}, which hooks/hooks.json runs"
            for script in sorted(scripts(load(default)) - loaded)
        ]

for error in errors:
    print(f"ERROR {error}")
print(f"codex hooks: {len(plugins)} plugins, {len(errors)} errors")
sys.exit(1 if errors else 0)

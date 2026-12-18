"""Require matching plugin metadata and a stable version bump for a PR."""

import json
import re
import subprocess
import sys
from pathlib import Path


def version_tuple(version):
    pattern = r"(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)"
    if not isinstance(version, str) or not re.fullmatch(pattern, version):
        raise ValueError(f"Expected MAJOR.MINOR.PATCH, got {version!r}")
    return tuple(map(int, version.split(".")))


def check(previous, claude, codex):
    version = claude.get("version")
    current = version_tuple(version)
    for field in ("name", "version", "description", "author", "homepage", "license"):
        if claude.get(field) != codex.get(field):
            raise ValueError(f"Use the same {field} in the Claude and Codex manifests.")
    if previous is not None and current <= version_tuple(previous):
        raise ValueError(f"Increase the plugin version from {previous} in both manifests.")
    return version


def main(base, plugin):
    claude = Path(plugin, ".claude-plugin/plugin.json")
    codex = Path(plugin, ".codex-plugin/plugin.json")
    previous_manifest = subprocess.check_output(["git", "show", f"{base}:{claude.as_posix()}"], text=True)
    previous = json.loads(previous_manifest).get("version")
    version = check(previous, json.loads(claude.read_text()), json.loads(codex.read_text()))
    print(f"Plugin version: {previous or 'unversioned'} -> {version}")


if __name__ == "__main__":
    try:
        main(*sys.argv[1:])
    except ValueError as error:
        sys.exit(str(error))

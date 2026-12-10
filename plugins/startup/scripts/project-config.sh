#!/usr/bin/env bash
# project-config.sh — sourced, not run. Where this project's config files are: config.md § Lookup (plugin root).
# Shared file: the same copy in startup-skills (plugins/startup), startup-dev, startup-ops, startup-product-ops.
#
#   project_config_dir  [start dir]        — prints the folder that holds this project's notion-itsm.md:
#       1. $STARTUP_CONFIG_DIR;
#       2. .startup/ of the start dir (default: $CLAUDE_PROJECT_DIR, else $PWD), then of each parent folder up to and
#          including $HOME;
#       3. the plugin root (a fork's committed copy).
#     A notion-itsm.md with an unfilled `{{` counts as missing. Exit 1 and no output when none is found.
#   project_config_file <name> [start dir] — prints the path of <name> (notion-itsm.md, access.conf, components.md,
#       extensions.md…): from project_config_dir, else from the plugin root (fork defaults, e.g. access.conf). Exit 1
#       and no output when neither has it.
#
# The plugin root: $PROJECT_CONFIG_PLUGIN_ROOT if the caller set it, else one level above this script.

PROJECT_CONFIG_PLUGIN_ROOT="${PROJECT_CONFIG_PLUGIN_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

_project_config_map_ok() { [ -f "$1/notion-itsm.md" ] && ! grep -q '{{' "$1/notion-itsm.md"; }

project_config_dir() {
  local d="${1:-${CLAUDE_PROJECT_DIR:-$PWD}}" home="${HOME:-/}"
  if [ -n "${STARTUP_CONFIG_DIR:-}" ] && _project_config_map_ok "$STARTUP_CONFIG_DIR"; then
    printf '%s' "$STARTUP_CONFIG_DIR"; return 0
  fi
  d="$(cd "$d" 2>/dev/null && pwd)" || d=""
  while [ -n "$d" ]; do
    if _project_config_map_ok "$d/.startup"; then printf '%s' "$d/.startup"; return 0; fi
    [ "$d" = "$home" ] || [ "$d" = "/" ] && break
    d="$(dirname "$d")"
  done
  if _project_config_map_ok "$PROJECT_CONFIG_PLUGIN_ROOT"; then printf '%s' "$PROJECT_CONFIG_PLUGIN_ROOT"; return 0; fi
  return 1
}

project_config_file() {
  local name="${1:?file name}" dir
  if dir="$(project_config_dir "${2:-}")" && [ -f "$dir/$name" ]; then printf '%s' "$dir/$name"; return 0; fi
  if [ -f "$PROJECT_CONFIG_PLUGIN_ROOT/$name" ]; then printf '%s' "$PROJECT_CONFIG_PLUGIN_ROOT/$name"; return 0; fi
  return 1
}

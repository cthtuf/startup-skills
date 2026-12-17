#!/usr/bin/env bash
# SessionStart hook: say once where this project's config is, so a skill does not look for it again
# (config.md § Session line). The lookup is config.md § Lookup — scripts/project-config.sh.
# Prints one line starting with `project config:`. Never fails a session (always exits 0).
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT_CONFIG_PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$HERE}"
printf '%s\n' 'Secrets: emit only safe metadata. On exposure, stop and hand sanitized details to the installed security-monitor skill in leak mode to file a Security incident.'
# shellcheck source=../scripts/project-config.sh
. "$HERE/scripts/project-config.sh" 2>/dev/null || exit 0

if ! dir="$(project_config_dir)"; then
  echo "project config: none — this folder is not linked to a Notion workspace; a skill that needs Notion stops and sends the person to \`setup\` of the base plugin (config.md § Lookup)."
  exit 0
fi

files=""
for f in notion-itsm.md extensions.md components.md access.conf; do
  [ -f "$dir/$f" ] && files="$files${files:+, }$f"
done
real="$(cd "$dir" 2>/dev/null && pwd -P)"
[ "$real" = "$dir" ] && where="$dir" || where="$dir -> $real"

# The `This product` row of notion-itsm.md § Scope (`| This product … | `<name>` |`).
product="$(awk -F'|' '{ k=$2; gsub(/^ +| +$/, "", k); if (k ~ /^This product( |$)/) { v=$3; gsub(/^ +| +$|`/, "", v); print v; exit } }' "$dir/notion-itsm.md" 2>/dev/null)"

echo "project config: $where ($files)${product:+ — product $product}. Skills take these files from here and do not look them up again (config.md § Session line); read each one once per session."
exit 0

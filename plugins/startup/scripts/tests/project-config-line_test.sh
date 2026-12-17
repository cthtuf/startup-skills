#!/usr/bin/env bash
# Tests hooks/project-config-line.sh offline: fake project folders with and without a map.
# Run: bash scripts/tests/project-config-line_test.sh — exit 0 when all cases pass.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK="$HERE/../../hooks/project-config-line.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0
ok() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; FAILED=1; }
has() { case "$3" in *"$2"*) ok "$1" ;; *) fail "$1: «$2» not in «$3»" ;; esac; }
run() { HOME="$TMP" CLAUDE_PROJECT_DIR="$1" CLAUDE_PLUGIN_ROOT="$TMP/plugin" STARTUP_CONFIG_DIR="${2:-}" bash "$HOOK"; }
mkdir -p "$TMP/plugin"

# A folder with its own map.
mkdir -p "$TMP/acme/.startup"
printf '## Scope\n\n| Key | Value |\n|---|---|\n| This product (`product` label) | `acme` |\n' >"$TMP/acme/.startup/notion-itsm.md"
: >"$TMP/acme/.startup/extensions.md"
out="$(run "$TMP/acme")"
has "own map: path" "project config: $TMP/acme/.startup (notion-itsm.md, extensions.md)" "$out"
has "own map: product" "— product acme." "$out"

# A sub-folder finds the parent's map.
mkdir -p "$TMP/acme/repo/src"
has "parent map" "project config: $TMP/acme/.startup " "$(run "$TMP/acme/repo/src")"

# .startup as a link into a docs repository clone.
mkdir -p "$TMP/acme-docs/.startup" "$TMP/linked"
cp "$TMP/acme/.startup/notion-itsm.md" "$TMP/acme-docs/.startup/"
ln -s ../acme-docs/.startup "$TMP/linked/.startup"
has "link: both paths" "project config: $TMP/linked/.startup -> $TMP/acme-docs/.startup (notion-itsm.md)" "$(run "$TMP/linked")"

# $STARTUP_CONFIG_DIR wins.
has "STARTUP_CONFIG_DIR" "project config: $TMP/acme-docs/.startup " "$(run "$TMP/acme" "$TMP/acme-docs/.startup")"

# Placeholders count as no map; nothing found says so; exit 0 either way.
mkdir -p "$TMP/tpl/.startup"
printf '| This product | `{{product}}` |\n' >"$TMP/tpl/.startup/notion-itsm.md"
has "placeholders → none" "project config: none" "$(run "$TMP/tpl")"
mkdir -p "$TMP/empty"
out="$(run "$TMP/empty")"; rc=$?
has "no map → none" "project config: none" "$out"
has "secret incidents go to security-monitor" "security-monitor skill in leak mode" "$out"
[ "$rc" = 0 ] && ok "exit 0" || fail "exit $rc"

exit "$FAILED"

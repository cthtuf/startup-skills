#!/usr/bin/env bash
# Tests scripts/role-plugins.sh offline: a fake marketplace, a fake `claude plugin list --json`, fake install dirs.
# Run: bash scripts/tests/role-plugins_test.sh — exit 0 when all cases pass.
set -u

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT="$HERE/../role-plugins.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0
ok() { echo "ok    $1"; }
fail() { echo "FAIL  $1"; FAILED=1; }
expect() { if [ "$2" = "$3" ]; then ok "$1"; else fail "$1: expected «$2», got «$3»"; fi; }

command -v jq >/dev/null || { echo "skip  role-plugins: no jq"; exit 0; }

# A fork: renamed plugins, plus a platform's ops plugin from another repo.
mkdir -p "$TMP/market/.claude-plugin"
cat >"$TMP/market/.claude-plugin/marketplace.json" <<'JSON'
{ "name": "acme-skills", "plugins": [
  { "name": "acme", "source": "./plugins/acme" },
  { "name": "acme-product", "source": "x" }, { "name": "acme-product-ops", "source": "x" },
  { "name": "acme-dev", "source": "x" }, { "name": "acme-ops", "source": "x" },
  { "name": "platform-ops", "source": "x" }, { "name": "humanizer", "source": "x" } ] }
JSON
M="$TMP/market/.claude-plugin/marketplace.json"
plan() { bash "$SCRIPT" plan "$M" "$@" | awk -F'\t' '$2 == "want" { print $1 }' | paste -sd, -; }

expect "developer" "acme-dev" "$(plan developer)"
expect "qa" "acme-product-ops,acme-dev" "$(plan qa)"
expect "po" "acme-product,acme-product-ops" "$(plan po)"
expect "marketing" "acme-product-ops" "$(plan marketing)"
expect "support" "acme-product-ops" "$(plan support)"
expect "devops: every *-ops but *-product-ops" "acme-ops,platform-ops" "$(plan devops)"
expect "roles add up, comma or space" "acme-product,acme-product-ops,acme-dev" "$(plan developer,po)"
expect "same, as two arguments" "acme-product,acme-product-ops,acme-dev" "$(plan developer po)"
expect "other = role plugins not wanted; base and non-role skipped" \
  "acme-product,acme-product-ops,acme-ops,platform-ops" \
  "$(bash "$SCRIPT" plan "$M" developer | awk -F'\t' '$2 == "other" { print $1 }' | paste -sd, -)"
bash "$SCRIPT" plan "$M" admin >/dev/null 2>&1
expect "unknown role → exit 2" 2 $?

# Installed plugins: dev here and in another project, product-ops here without bin/forge, ops elsewhere.
c="$TMP/cache/acme-skills"
mkdir -p "$c/acme-dev/v1/bin" "$c/acme-product-ops/v1" "$c/acme-ops/v1/bin" "$TMP/proj" "$TMP/other" "$TMP/third"
touch "$c/acme-dev/v1/bin/forge" "$c/acme-ops/v1/bin/forge"
cat >"$TMP/list.json" <<JSON
[ { "id": "acme@acme-skills", "scope": "project", "projectPath": "$TMP/proj", "installPath": "$c/acme/v1" },
  { "id": "acme-product-ops@acme-skills", "scope": "project", "projectPath": "$TMP/proj", "installPath": "$c/acme-product-ops/v1" },
  { "id": "acme-dev@acme-skills", "scope": "project", "projectPath": "$TMP/proj", "installPath": "$c/acme-dev/v1" },
  { "id": "acme-ops@acme-skills", "scope": "project", "projectPath": "$TMP/other", "installPath": "$c/acme-ops/v1" },
  { "id": "acme@other-market", "scope": "user", "installPath": "/nowhere" } ]
JSON
export PLUGIN_LIST_JSON="$TMP/list.json"
expect "market of the base plugin" "acme-skills" "$(bash "$SCRIPT" market acme)"
expect "root: this project's plugin with bin/forge" "$c/acme-dev/v1" "$(cd "$TMP/proj" && bash "$SCRIPT" root acme-skills)"
(cd "$TMP/third" && bash "$SCRIPT" root acme-skills >/dev/null 2>&1)
expect "root: another project's install does not count" 3 $?
expect "root: ops preferred" "$c/acme-ops/v1" \
  "$(cd "$TMP/proj" && jq '.[3].projectPath = "'"$TMP/proj"'"' "$TMP/list.json" >"$TMP/list2.json" && PLUGIN_LIST_JSON="$TMP/list2.json" bash "$SCRIPT" root acme-skills)"

mkdir -p "$TMP/codex/plugins/cache/acme-skills/acme-product-ops/v2/bin"
touch "$TMP/codex/plugins/cache/acme-skills/acme-product-ops/v2/bin/forge"
expect "root in Codex: the plugin cache" "$TMP/codex/plugins/cache/acme-skills/acme-product-ops/v2" \
  "$(CODEX_HOME="$TMP/codex" bash "$SCRIPT" root acme-skills --host codex)"

printf '{"acme-skills": {"installLocation": "%s"}}' "$TMP/market" >"$TMP/known.json"
expect "manifest of the market" "$M" "$(KNOWN_MARKETPLACES="$TMP/known.json" bash "$SCRIPT" manifest acme-skills)"

# edition: a role plugin beyond *-product that the person can reach → full
E="$TMP/edition.json"
printf '%s' '{"plugins":[{"name":"acme","source":"./plugins/startup"},{"name":"acme-product","source":{"source":"github","repo":"o/acme-product"}},{"name":"acme-dev","source":{"source":"github","repo":"o/acme-dev"}},{"name":"acme-ops","source":{"source":"git","url":"https://git.example/o/acme-ops.git"}}]}' >"$E"
expect "edition: no access to private plugins → demo" demo "$(REPO_PROBE=false bash "$SCRIPT" edition "$E")"
expect "edition: access → full" full "$(REPO_PROBE=true bash "$SCRIPT" edition "$E")"
printf '#!/bin/sh\n[ "$1" = "https://git.example/o/acme-ops.git" ]\n' >"$TMP/probe"; chmod +x "$TMP/probe"
expect "edition: a git url source counts" full "$(REPO_PROBE="$TMP/probe" bash "$SCRIPT" edition "$E")"
printf '%s' '{"plugins":[{"name":"acme","source":"./plugins/startup"},{"name":"acme-product","source":"./plugins/product"}]}' >"$TMP/e2.json"
expect "edition: product only → demo" demo "$(REPO_PROBE=true bash "$SCRIPT" edition "$TMP/e2.json")"
printf '%s' '{"plugins":[{"name":"acme","source":"./plugins/startup"},{"name":"acme-dev","source":"./plugins/dev"}]}' >"$TMP/e3.json"
expect "edition: a role plugin inside the marketplace → full" full "$(REPO_PROBE=false bash "$SCRIPT" edition "$TMP/e3.json")"

[ "$FAILED" = 0 ] && echo "all role-plugins cases passed" || exit 1

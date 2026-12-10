#!/usr/bin/env bash
# Role → plugins of this marketplace, and the installed role plugin that carries bin/forge. Used by
# setup-workstation; the role → plugin table is roles.md § Plugins (plugin root). Plain sh + jq, no network.
#
# Usage:
#   role-plugins.sh market <base plugin>
#       prints the marketplace the base plugin is installed from (`claude plugin list --json`).
#   role-plugins.sh manifest <market>
#       prints the path of that marketplace's .claude-plugin/marketplace.json (known_marketplaces.json).
#   role-plugins.sh plan <marketplace.json> <role>[,<role>…] […]
#       TSV for every role plugin of the marketplace: <name> <TAB> want | other. Roles add up (union).
#       Names are matched by suffix, so a fork's renamed plugins need no override:
#         developer → *-dev; qa → *-dev, *-product-ops; po → *-product, *-product-ops;
#         marketing, support → *-product-ops; devops → *-ops that is not *-product-ops.
#       Exit 2 on an unknown role.
#   role-plugins.sh root <market> [--host claude|codex]
#       prints the root of an installed plugin of <market> that has bin/forge (preference: ops, dev,
#       product-ops); Claude Code — this project's or user-scope installs; Codex — the plugin cache. Exit 3: none.
#   role-plugins.sh edition <marketplace.json>
#       prints `full` when this person can install at least one role plugin beyond *-product (its source is in
#       the marketplace repo itself, or its repository answers with the person's credentials), else `demo`.
#       The only subcommand that uses the network (`gh api`, else `git ls-remote`).
#
# Inputs (for tests): PLUGIN_LIST_JSON — a file with `claude plugin list --json` output (default: run it);
# KNOWN_MARKETPLACES — default ~/.claude/plugins/known_marketplaces.json; CODEX_HOME — default ~/.codex;
# REPO_PROBE — a command run as `$REPO_PROBE <github owner/name | git url>`, exit 0 = reachable (default: gh / git).
set -euo pipefail

die() { echo "$1" >&2; exit "${2:-2}"; }
command -v jq >/dev/null || die "jq is required"

plugin_list() {
  if [ -n "${PLUGIN_LIST_JSON:-}" ]; then cat "$PLUGIN_LIST_JSON"; else claude plugin list --json; fi
}

# Role plugin kind by name suffix: dev | product-ops | product | ops | "" (not a role plugin).
kind() {
  case "$1" in
    *-product-ops) echo product-ops ;;
    *-product) echo product ;;
    *-dev) echo dev ;;
    *-ops) echo ops ;;
    *) echo "" ;;
  esac
}

kinds_of_role() {
  case "$1" in
    developer) echo dev ;;
    qa) echo "dev product-ops" ;;
    po) echo "product product-ops" ;;
    marketing|support) echo product-ops ;;
    devops) echo ops ;;
    *) die "unknown role: $1 (developer, qa, po, marketing, support, devops)" ;;
  esac
}

cmd_market() {
  local base="${1:?base plugin name}"
  plugin_list | jq -r --arg p "$base@" '[.[] | select(.id | startswith($p)) | .id | sub("^[^@]*@"; "")] | unique | .[]' \
    | head -n1 | grep . || die "$base is not installed (claude plugin list)" 3
}

cmd_manifest() {
  local market="${1:?market}" known="${KNOWN_MARKETPLACES:-$HOME/.claude/plugins/known_marketplaces.json}" dir
  [ -f "$known" ] || die "no $known" 3
  dir=$(jq -r --arg m "$market" '.[$m].installLocation // empty' "$known")
  [ -n "$dir" ] && [ -f "$dir/.claude-plugin/marketplace.json" ] || die "marketplace $market not found in $known" 3
  echo "$dir/.claude-plugin/marketplace.json"
}

cmd_plan() {
  local manifest="${1:?marketplace.json}" want=" " role k name
  shift
  [ $# -gt 0 ] || die "no roles"
  [ -f "$manifest" ] || die "no $manifest"
  for role in $(printf '%s\n' "$@" | tr ',' ' '); do
    k=$(kinds_of_role "$role") || exit 2
    want="$want$k "
  done
  jq -r '.plugins[].name' "$manifest" | while IFS= read -r name; do
    k=$(kind "$name")
    [ -n "$k" ] || continue
    case "$want" in *" $k "*) printf '%s\twant\n' "$name" ;; *) printf '%s\tother\n' "$name" ;; esac
  done
}

cmd_root() {
  local market="${1:?market}" host=claude roots k r
  shift
  [ "${1:-}" = --host ] && host="${2:?claude|codex}"
  if [ "$host" = codex ]; then
    roots=$(ls -1dt "${CODEX_HOME:-$HOME/.codex}/plugins/cache/$market"/*/*/ 2>/dev/null || true)
  else
    roots=$(plugin_list | jq -r --arg m "@$market" --arg pwd "$PWD" \
      '.[] | select(.id | endswith($m)) | select(.scope == "user" or .projectPath == $pwd) | .installPath')
  fi
  for k in ops dev product-ops; do
    while IFS= read -r r; do
      [ -n "$r" ] || continue
      r=${r%/}
      [ "$(kind "$(basename "$(dirname "$r")")")" = "$k" ] || [ "$(kind "$(basename "$r")")" = "$k" ] || continue
      [ -f "$r/bin/forge" ] && { echo "$r"; return 0; }
    done <<<"$roots"
  done
  die "no installed plugin of $market with bin/forge — install the role plugins first" 3
}

probe() {
  if [ -n "${REPO_PROBE:-}" ]; then $REPO_PROBE "$1" >/dev/null 2>&1; return; fi
  case "$1" in
    *://*|git@*) GIT_TERMINAL_PROMPT=0 timeout 20 git ls-remote "$1" HEAD >/dev/null 2>&1 ;;
    *) if command -v gh >/dev/null; then gh api "repos/$1" --silent >/dev/null 2>&1
       else GIT_TERMINAL_PROMPT=0 timeout 20 git ls-remote "https://github.com/$1.git" HEAD >/dev/null 2>&1; fi ;;
  esac
}

cmd_edition() {
  local manifest="${1:?marketplace.json}" name src k
  [ -f "$manifest" ] || die "no $manifest"
  while IFS=$'\t' read -r name src; do
    k=$(kind "$name")
    case "$k" in dev|ops|product-ops) ;; *) continue ;; esac
    case "$src" in ./*|../*) echo full; return 0 ;; esac
    [ -n "$src" ] && probe "$src" && { echo full; return 0; }
  done < <(jq -r '.plugins[] | [.name, (.source | if type == "string" then . else (.repo // .url // "") end)] | @tsv' "$manifest")
  echo demo
}

sub="${1:-}"
shift || true
case "$sub" in
  market) cmd_market "$@" ;;
  manifest) cmd_manifest "$@" ;;
  plan) cmd_plan "$@" ;;
  root) cmd_root "$@" ;;
  edition) cmd_edition "$@" ;;
  *) die "usage: role-plugins.sh market|manifest|plan|root|edition … (see the header)" ;;
esac

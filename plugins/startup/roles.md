# Roles — plugins, access and machine setup per role

The single source of the roles. Read by `setup-workstation` (this plugin: the person sets up the machine) and by
`access-bundle` (the ops plugin: the owner issues access; the bundle format, where each value goes, registries,
Forgejo accounts and the access registers — `access.md` of the ops plugin). One person × one product.
`§ Scope` below = `notion-itsm.md` § Scope (the project's map, found by `config.md`). A project on the demo
template has no roles to set up: `setup` installs the product plugin and stops there.

## Roles
A person may have several roles; the needs add up.

| Role | Plugins (§ Plugins) | Bundle keys | Set up on the machine | Monitors |
|---|---|---|---|---|
| `developer` | `*-dev` | `REGISTRY_NPM_*` + `REGISTRY_PYPI_*` (if the product has private registries), `LANGFUSE_*` (if § Scope has Langfuse), `GRAFANA_HEARTBEAT_*` (if runs `dev-monitor`), `KUBECONFIG_B64` (optional) | skills, docs, private npm/PyPI registries, Langfuse, Figma (UI work), Chrome profile for `dev-e2e` | `dev-monitor` (optional) |
| `qa` | `*-dev`, `*-product-ops` | `KUBECONFIG_B64` + `KUBE_NAMESPACE` (required when § Scope has no Grafana), `SANDBOX_LOGIN`, `GRAFANA_HEARTBEAT_*` | skills, docs, Chrome profile with the sandbox account, kubectl alias | `bugfix-monitor` |
| `po` | `*-product`, `*-product-ops` | `GRAFANA_HEARTBEAT_*` | skills, docs | `product-monitor` |
| `marketing` | `*-product-ops` | `GRAFANA_HEARTBEAT_*` | skills | `marketing-monitor` |
| `support` | `*-product-ops` | `GRAFANA_HEARTBEAT_*`, `SANDBOX_LOGIN` | skills, docs, Chrome profile | `support-monitor` (alerted) |
| `devops` | the ops plugin: `*-ops` that is not `*-product-ops` | `CLOUD_TOKEN` + `CLOUD_ENV`, `KUBECONFIG_B64` + `KUBE_NAMESPACE`, `GRAFANA_HEARTBEAT_*`, `LANGFUSE_*`, `REGISTRY_NPM_*` + `REGISTRY_PYPI_*` (if any) | tools and age key (`infra-change/references/workstation.md` of the ops plugin), `infra` clone, private registries | `infra-monitor`, `security-monitor` (alerted) |

Everyone: this base plugin, GitHub org membership (`GitHub org` in § Scope), a Forgejo account when § Scope has
`forge host`, the Notion teamspaces of the product and of the platform (the one holding the platform registers),
the claude.ai Notion connector, the claude.ai Grafana Cloud connector (unless § Scope says there is no
observability stack).
**No observability stack** (§ Scope `Monitoring stacks` = none): no `LANGFUSE_*` and no Grafana connector step for this
product. `GRAFANA_HEARTBEAT_*` stays: monitors still push their heartbeat to the platform's Grafana (`monitor-heartbeat.md`).
Never in a bundle: passwords (the sandbox password goes through the password manager), the age private key (the
person generates it; only `Public key: age1…` goes to the owner), anything for another product.

## Plugins
The «Plugins» column names plugins of **this product's marketplace** (the fork of `startup-skills` the base plugin
was installed from) by the **suffix** of their name, so a fork that renames its plugins (`acme-dev`) needs no
override here; a fork may also list a platform's ops plugin from another repo — it is matched the same way.
`scripts/role-plugins.sh plan <marketplace.json> <roles>` applies the column.
- Roles add up: the set is the union. Already installed plugins are skipped.
- Every role gets at least one of `*-dev`, `*-product-ops`, `*-ops`: they carry `bin/forge` and the access scripts
  (`scripts/apply-access-bundle.sh`, `scripts/forge-remotes.sh`, `scripts/issue-registry-account.sh --verify`),
  which `setup-workstation` runs from such a plugin's root (`scripts/role-plugins.sh root <market>`). This plugin
  has no `bin/` folder on purpose: claude.ai and Cowork refuse plugins that have one.
- Plugins of roles the person does not have: offer to disable them in this product's folder, never uninstall.
- Claude Code installs them `--scope project` in the product's folder; Codex installs plugins per user in
  `/plugins` (`hosts.md`). New plugins load in a new session or after `/reload-plugins`.

# Startup with AI Dev — skills

Skills for building a startup where people work together with AI agents (Claude Code / Codex) on top of a Notion
workspace: from the first product idea to development, release, operations and support.

This repository is the **marketplace** and the **base plugin**. Install it once; `setup` links a project folder to
your duplicate of the Notion template — as many projects as you like, no fork. On the full template
`setup-workstation` installs only the plugins of your roles — every agent loads only the skills it needs, and every
person gets access only to their area.

| Plugin | For whom | Skills |
|---|---|---|
| `startup` (here) | everyone | `setup` — links a project folder to its Notion duplicate (`.startup/`); `setup-workstation` — the plugins of your roles, access, docs and connectors for one product; `handle-meeting-notes` — a meeting into decisions, tasks, questions and signals in Notion |
| [`startup-product`](https://github.com/cthtuf/startup-product) | founder, product owner | `product-start`, `product-new-idea`, `product-competitors`, `product-custdev`, `product-team-plan`, `product-resources-plan`, `product-review` |
| `startup-product-ops` | PM, PO, support, marketing | answering product questions, exploratory testing, product monitor, support triage and monitor, marketing monitor |
| `startup-dev` | engineers, QA | plan → code → review gates → deploy → E2E, bugfix pipeline, hotfix |
| `startup-ops` | DevOps, security | infra changes, deploy manifests, incidents, on-call and security monitors, access |

**Access.** `startup` and `startup-product` are public. `startup-product-ops`, `startup-dev` and `startup-ops`
are private repositories: they install only with access, which comes together with the full Notion template —
contact the author ([github.com/cthtuf](https://github.com/cthtuf)). Without them the public skills stop at a Notion
record in the right status.

## Install

Setting up is two steps: install the plugins **once per machine**, then run **`setup` in each product's folder**.
`setup` links the folder to the product's Notion and, with the full version, to its docs repository; every skill
run in that folder then works with that product (`plugins/startup/config.md`). Another folder — another product.
The base plugin's SessionStart hook says once per session where that product's config is (`project config: …`), so
the skills do not look for it again.

### 1. Install the plugins (once)

Below `<owner>/<market>` is the marketplace repository (`cthtuf/startup-skills`, or your company's fork of it),
`<market>` — the `name` in its `.claude-plugin/marketplace.json`, `<base>` — its base plugin (`startup` here; a fork
renames it, and the commands follow: `/<base>:setup`).

**Claude Code**
```bash
claude plugin marketplace add <owner>/<market>
claude plugin install <base>@<market>
claude mcp add --scope user --transport http notion https://mcp.notion.com/mcp
```
User scope: every folder sees them. Then in a session `/mcp` → notion → authenticate. A team that pins the plugins
per product adds `--scope project` to the first two commands in the product's folder instead, or commits the
folder's `.claude/settings.json` (from `templates/project-settings.json`).

**Codex** (`plugins/startup/hosts.md`): `codex plugin marketplace add <owner>/<market>`, then `/plugins` → install
`<base>`; Notion: `codex mcp add notion --url https://mcp.notion.com/mcp`.

### 2. Set up a product: `setup` in its folder

Make a folder for the product (e.g. `<workspace>/<Product>`), open a session in it and run `setup` with **one** of
two links:

| You have | Run | What `setup` does |
|---|---|---|
| a new duplicate of the Notion template | `/<base>:setup <link to the Homepage of your copy>` | finds the databases of your copy, shows them for confirmation and saves the map to `.startup/`; with the full version it also creates the product's docs repository from [startup-docs](https://github.com/cthtuf/startup-docs) (or your company's docs fork) and keeps the map there |
| a product someone already set up | `/<base>:setup <docs repository>` — `owner/name`, its GitHub link or clone URL (Forgejo, GitLab) | clones the docs repository next to the folder and links `.startup` to its map: no Homepage link, no scan — whoever set the repository up did that (full version only) |

No link → `setup` asks: with the full version, first whether the product already has a docs repository (it offers
the clones it finds next to the folder), else the Homepage link. Codex: `$<base>:setup <link>`.

Then, with the full version, `setup` offers to set up your workstation: pick your roles and `setup-workstation`
installs the plugins of those roles (`roles.md` § Plugins), access, docs and connectors, step by step; or «later»
(`/<base>:setup-workstation` in the folder). Open a new session (or `/reload-plugins`) to load new plugins; a re-run
of either skill continues where it stopped. Give `setup` the path to your access file too, if the owner sent you
one: `/<base>:setup <link> <path to access-<product>-<login>.env>`.

Run `/<base>:setup` again in the folder any time: it checks the link, and on a docs repository it pulls the map.

**Founder with the free demo.** The public demo template and the public plugins (`startup`, `startup-product`):
duplicate the [«Startup with AI Dev» template](https://gifted-profit-a25.notion.site/Startup-with-AI-Dev-Demo-Homepage-f7da34ceee6082b39ff88121ab74eeb6)
into your Notion (Duplicate, top right), run `/startup:setup <link to the Homepage of your copy>` in a new folder —
it installs `startup-product` if needed — and start with `/startup-product:product-start`. One folder per project
or hypothesis, as many as you like.

The private plugins (`startup-product-ops`, `startup-dev`, `startup-ops`) install only with access to their
repositories; without it `setup` works as the demo, and `setup-workstation` names what to ask for and installs the
rest.

## Layout

```
.claude-plugin/marketplace.json   the catalog of all five plugins
plugins/startup/                  the base plugin: skills/, config.md, roles.md, handoff.md, hosts.md, hooks/, scripts/,
                                  templates/notion-itsm.md.template (no bin/: claude.ai and Cowork refuse plugins
                                  that have one)
templates/                        extensions.md.template, project-settings.json (for forks and teams)
```

Shared conventions (`handoff.md` — the «What's next» ending of every skill, `hosts.md` — Claude Code vs Codex,
`config.md` — where a skill finds the project's map, `scripts/project-config.sh` — the same lookup in shell)
are **copied** into every plugin: a plugin reads files only from its own root. This repository is their source;
when you change one, copy it to the other repositories in the same change.

## Plugin versions

Each pull request must increase the base plugin version in both `plugins/startup/.claude-plugin/plugin.json` and `plugins/startup/.codex-plugin/plugin.json`. CI checks that the manifests agree, compares the version with the target branch, and smoke-tests installation of `startup` with Codex.

## Forking

To fork this repository for your product or sync a fork with upstream — follow [FORKING.md](FORKING.md).

## License

[CC BY-NC 4.0](LICENSE) © Sergey Yarlov ([github.com/cthtuf](https://github.com/cthtuf)).
Use and adapt it for your own startup, share it with credit — «Startup with AI Dev by Sergey Yarlov» with a link
to this repository, and say what you changed. Selling it, or using it in a paid product or course, is not allowed
without the author's permission.

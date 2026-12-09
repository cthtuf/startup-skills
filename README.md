# Startup with AI Dev — skills

Skills for building a startup where people work together with AI agents (Claude Code / Codex) on top of a Notion
workspace: from the first product idea to development, release, operations and support.

This repository is the **marketplace** and the **base plugin**. Install the base plugin once; its `setup-workstation`
installs only the plugins of your roles — every agent loads only the skills it needs, and every person gets access
only to their area.

| Plugin | For whom | Skills | Access |
|---|---|---|---|
| `startup` (here) | everyone | `setup-workstation` — the plugins of your roles, access, docs and connectors for one product; `handle-meeting-notes` — a meeting into decisions, tasks, questions and signals in Notion | public |
| [`startup-product`](https://github.com/cthtuf/startup-product) | founder, product owner | `product-start`, `product-competitors`, `product-team-plan`, `product-resources-plan`, `product-new-idea`, `product-custdev`, `product-review` | public |
| `startup-product-ops` | PM, PO, support, marketing | answering product questions, exploratory testing, product monitor, support triage and monitor, marketing monitor | full version |
| `startup-dev` | engineers, QA | plan → code → review gates → deploy → E2E, bugfix pipeline, hotfix | full version |
| `startup-ops` | DevOps, security | infra changes, deploy manifests, incidents, on-call and security monitors, access | full version |

**Full version.** `startup-product-ops`, `startup-dev` and `startup-ops` are private. The public skills mention
them where the work continues there — without them the public skills stop at a Notion record in the right status.
For access to the full version and the full Notion template — contact the author
([github.com/cthtuf](https://github.com/cthtuf)).

## Install

One product = one folder (e.g. `<workspace>/<Product>`); run everything in it. Below `<owner>/<market>` is the
marketplace repo (`cthtuf/startup-skills`, or your company's fork of it), `<market>` — the `name` in its
`.claude-plugin/marketplace.json` and `<base>` — its base plugin (`startup` here).

**Claude Code**

1. Add the marketplace to the project: `claude plugin marketplace add <owner>/<market> --scope project`
2. Install the base plugin: `claude plugin install <base>@<market> --scope project`
3. Open a Claude Code session in the folder and type `/<base>:setup-workstation` (add the path to your access file
   if the owner gave you one). It asks your roles, installs the role plugins at the project level
   (`roles.md` § Plugins), and sets up the rest step by step.
4. Open a new session (or `/reload-plugins`) to load the new plugins. Run `setup-workstation` again any time — it
   continues where it stopped.

**Codex** (`plugins/startup/hosts.md`: plugins are installed in the Codex UI, per user)

1. Add the marketplace: `codex plugin marketplace add <owner>/<market>`
2. In Codex, `/plugins` → install `<base>`.
3. Open a chat in the product's folder and type `$<base>:setup-workstation`. It names the plugins of your roles;
   install them in `/plugins` the same way, say "done", and it goes on with the rest.
4. Start a new chat to load them; a re-run of `setup-workstation` continues where it stopped.

The private plugins (`startup-product-ops`, `startup-dev`, `startup-ops`) install only with access to their
repositories; without it `setup-workstation` names what to ask for and installs the rest.
For a team, commit the project's `.claude/settings.json` (from `templates/project-settings.json`): everyone who opens
the folder gets the marketplace and the plugins it enables.

Then connect Notion (`claude mcp add --scope local --transport http notion https://mcp.notion.com/mcp`, `/mcp` →
authenticate), duplicate the «Startup with AI Dev» Notion template into your workspace and fill
`notion-itsm.md` (FORKING.md, step 3). Start with `/startup-product:product-start`.

## Layout

```
.claude-plugin/marketplace.json   the catalog of all five plugins
plugins/startup/                  the base plugin: skills/, roles.md, handoff.md, hosts.md, scripts/ (no bin/:
                                  claude.ai and Cowork refuse plugins that have one)
templates/                        notion-itsm.md.template, project-settings.json
```

Shared conventions (`handoff.md` — the «What's next» ending of every skill, `hosts.md` — Claude Code vs Codex)
are **copied** into every plugin: a plugin reads files only from its own root. This repository is their source;
when you change one, copy it to the other repositories in the same change.

## Forking

To fork this repository for your product or sync a fork with upstream — follow [FORKING.md](FORKING.md).

## License

[CC BY-NC 4.0](LICENSE) © Sergey Yarlov ([github.com/cthtuf](https://github.com/cthtuf)).
Use and adapt it for your own startup, share it with credit — «Startup with AI Dev by Sergey Yarlov» with a link
to this repository, and say what you changed. Selling it, or using it in a paid product or course, is not allowed
without the author's permission.

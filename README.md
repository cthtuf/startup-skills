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

### Founder: Notion only, any number of projects

The public demo template and the public plugins (`startup`, `startup-product`); nothing to fork.

1. Once per machine — Claude Code:
   ```bash
   claude plugin marketplace add cthtuf/startup-skills
   claude plugin install startup@startup-skills
   ```
   (user scope: every folder sees it). Connect Notion: `claude mcp add --scope user --transport http notion https://mcp.notion.com/mcp`,
   then `/mcp` → notion → authenticate. Codex — `plugins/startup/hosts.md`.
2. Per project or hypothesis:
   1. Duplicate the [«Startup with AI Dev» template](https://gifted-profit-a25.notion.site/Startup-with-AI-Dev-Demo-Homepage-f7da34ceee6082b39ff88121ab74eeb6)
      into your Notion (Duplicate, top right).
   2. Make a folder for the project, open a Claude Code session in it and type `/startup:setup <link to the
      Homepage of your copy>`. It installs `startup-product` if needed, finds the databases of your copy, shows
      them for confirmation and saves the map to `.startup/notion-itsm.md` in that folder.
   3. Start with `/startup-product:product-start`.

Every skill run in that folder works with that copy; another folder — another copy. Run `/startup:setup` again to
check the link or to rescan after you changed the template (`plugins/startup/config.md`).

### Team: full template, roles

One product = one folder (e.g. `<workspace>/<Product>`); run everything in it. Below `<owner>/<market>` is the
marketplace repo (`cthtuf/startup-skills`, or your company's fork of it), `<market>` — the `name` in its
`.claude-plugin/marketplace.json` and `<base>` — its base plugin (`startup` here).

**Claude Code**

1. Add the marketplace to the project: `claude plugin marketplace add <owner>/<market> --scope project`
2. Install the base plugin: `claude plugin install <base>@<market> --scope project`
3. Open a Claude Code session in the folder and type `/<base>:setup` (add the path to your access file if the owner
   gave you one). With access to the role plugins it asks whether the product already has a docs repository:
   - **yes** — it clones it next to the folder and takes the map of the Notion databases from its `.startup/`
     (`<folder>/.startup` becomes a link to it): no Homepage link, no scan — whoever set the repository up did that;
   - **no** — it asks the Homepage link of your duplicate of the full template, maps it, creates the docs repository
     from [startup-docs](https://github.com/cthtuf/startup-docs) (or your company's docs fork) and commits the map
     there, so everyone who joins the product later takes it from there.
   Then it offers to set up your workstation: your roles → `setup-workstation` installs the role plugins at the
   project level (`roles.md` § Plugins) and sets up the rest step by step; or «later».
4. Open a new session (or `/reload-plugins`) to load the new plugins. Run `setup-workstation` again any time — it
   continues where it stopped.

**Codex** (`plugins/startup/hosts.md`: plugins are installed in the Codex UI, per user)

1. Add the marketplace: `codex plugin marketplace add <owner>/<market>`
2. In Codex, `/plugins` → install `<base>`.
3. Open a chat in the product's folder and type `$<base>:setup <Homepage link>`. It names the plugins of your
   roles; install them in `/plugins` the same way, say "done", and it goes on with the rest.
4. Start a new chat to load them; a re-run continues where it stopped.

The private plugins (`startup-product-ops`, `startup-dev`, `startup-ops`) install only with access to their
repositories; without it `setup-workstation` names what to ask for and installs the rest.
For a team, commit the project's `.claude/settings.json` (from `templates/project-settings.json`): everyone who opens
the folder gets the marketplace and the plugins it enables; commit `.startup/` too if the folder is a repository.

## Layout

```
.claude-plugin/marketplace.json   the catalog of all five plugins
plugins/startup/                  the base plugin: skills/, config.md, roles.md, handoff.md, hosts.md, scripts/,
                                  templates/notion-itsm.md.template (no bin/: claude.ai and Cowork refuse plugins
                                  that have one)
templates/                        extensions.md.template, project-settings.json (for forks and teams)
```

Shared conventions (`handoff.md` — the «What's next» ending of every skill, `hosts.md` — Claude Code vs Codex,
`config.md` — where a skill finds the project's map)
are **copied** into every plugin: a plugin reads files only from its own root. This repository is their source;
when you change one, copy it to the other repositories in the same change.

## Forking

To fork this repository for your product or sync a fork with upstream — follow [FORKING.md](FORKING.md).

## License

[CC BY-NC 4.0](LICENSE) © Sergey Yarlov ([github.com/cthtuf](https://github.com/cthtuf)).
Use and adapt it for your own startup, share it with credit — «Startup with AI Dev by Sergey Yarlov» with a link
to this repository, and say what you changed. Selling it, or using it in a paid product or course, is not allowed
without the author's permission.

# Startup with AI Dev — skills

Skills for building a startup where people work together with AI agents (Claude Code / Codex) on top of a Notion
workspace: from the first product idea to development, release, operations and support.

This repository is the **marketplace** and the **base plugin**. Install it once, then install only the plugins of
your role — every agent loads only the skills it needs, and every person gets access only to their area.

| Plugin | For whom | Skills | Access |
|---|---|---|---|
| `startup` (here) | everyone | `handle-meeting-notes` — a meeting into decisions, tasks, questions and signals in Notion | public |
| [`startup-product`](https://github.com/cthtuf/startup-product) | founder, product owner | `product-start`, `product-competitors`, `product-team-plan`, `product-resources-plan`, `product-new-idea`, `product-answer-questions`, `product-custdev`, `product-review` | public |
| `startup-product-ops` | PM, support, marketing | exploratory testing, product monitor, support triage and monitor, marketing monitor | full version |
| `startup-dev` | engineers, QA | plan → code → review gates → deploy → E2E, bugfix pipeline, hotfix | full version |
| `startup-ops` | DevOps, security | infra changes, deploy manifests, incidents, on-call and security monitors, access | full version |

**Full version.** `startup-product-ops`, `startup-dev` and `startup-ops` are private. The public skills mention
them where the work continues there — without them the public skills stop at a Notion record in the right status.
For access to the full version and the full Notion template — contact the author
([github.com/cthtuf](https://github.com/cthtuf)).

## Install

```
/plugin marketplace add cthtuf/startup-skills
/plugin install startup@startup-skills
/plugin install startup-product@startup-skills     # founder / product owner
```

Or automatically for everyone who opens the project: copy `templates/project-settings.json` into the project's
`.claude/settings.json` and commit it; add the role plugins you need to `enabledPlugins`.
Codex: `codex plugin marketplace add cthtuf/startup-skills`, then `/plugins`.

Then connect Notion (`claude mcp add --scope local --transport http notion https://mcp.notion.com/mcp`, `/mcp` →
authenticate), duplicate the «Startup with AI Dev» Notion template into your workspace and fill
`notion-itsm.md` (FORKING.md, step 3). Start with `/startup-product:product-start`.

## Layout

```
.claude-plugin/marketplace.json   the catalog of all five plugins
plugins/startup/                  the base plugin: skills/, handoff.md, hosts.md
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

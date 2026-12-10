---
name: setup
description: Link this folder to a duplicate of the Startup with AI Dev Notion template — finds its databases from the Homepage link, saves the map to `.startup/` and sets up what that template needs (demo — product skills only; full — roles through setup-workstation). Once per project, in its folder; re-run to check or rescan. Activates on «настрой проект», «подключи шаблон», «новый проект», «сетап», «подключи Notion»; "setup", "link the notion template".
argument-hint: [link to the Homepage of your duplicate of the template] [path to the access file — full template only]
---

# Set up a project

> **Language.** Talk to the user in the user's language: questions, options, drafts and the "What's next" block. Section and field names quoted in this file are canonical; render them in the user's language unless they are database properties or values.

One run = one project = the folder this session runs in + one duplicate of the «Startup with AI Dev» Notion
template. The person installs the plugins once and runs this skill in every new project's folder; the skills
then read the project's map from `.startup/` (`config.md`, plugin root). The person may be a founder who has never
opened a terminal: short steps, one question at a time, `hosts.md` § Questions.

**This skill only reads Notion.** It writes nothing there and nothing outside `<project>/.startup/`, except
installing a plugin after the person's «yes».

## 0. Where am I
- `<base root>` — this plugin's root (two levels above this skill); `<base>` — `name` in its
  `.claude-plugin/plugin.json`; `<market>` — `bash <base root>/scripts/role-plugins.sh market <base>`; its
  `marketplace.json` — `bash <base root>/scripts/role-plugins.sh manifest <market>`. Codex: `<market>` is the
  marketplace the person added (`hosts.md`).
- `<project>` = the current folder. The home folder or `/` → stop: «make a folder for this project (e.g.
  `~/Projects/<name>`), open the session there and run me again».
- Look the map up as `config.md` § Lookup says and note **where** it was found.

## 1. Pick the mode
| Map found | Mode |
|---|---|
| `<project>/.startup/notion-itsm.md` | **Check** — § 6 |
| `.startup/` of a parent folder | say which folder and project (`This product`); ask: work in that project (nothing to do, stop) or link this folder to another duplicate (§ 2) |
| `$STARTUP_CONFIG_DIR` or the plugin root (a fork's map) | say the map is the team's; the full template → `setup-workstation` of this plugin; the person wants this folder linked to their own duplicate instead → § 2 |
| none | **New project** — § 2 |

## 2. Notion and the product plugin
1. **Notion connector.** The session must have the Notion tools (the claude.ai connector or an MCP server). None →
   the command for the host (`hosts.md`, «Notion MCP»), in Claude Code with `--scope user` instead of `--scope local`
   so every project folder has it; **[human]** authenticate; wait for «done»; a new session may be needed — then say «open a new
   session here and run `/<base>:setup` again».
2. **Product plugin.** Its name — the `*-product` plugin of `marketplace.json`
   (`bash <base root>/scripts/role-plugins.sh plan <marketplace.json> po`, the `*-product` line only). Installed
   (`claude plugin list --json`: `<name>@<market>` at user scope, or at project scope with this `projectPath`) →
   go on. Not installed → offer to install it in the **same scope as `<base>`**: user scope means every project
   folder sees it, which is what a founder with many projects wants:
   `claude plugin install <name>@<market> --scope <scope of base>`. Codex: name it, the person installs it in
   `/plugins` and says «done». After an install: its skills load in a new session or after `/reload-plugins`.

## 3. Find the databases
1. **The link.** The argument, else ask: «paste the link to the Homepage of your copy of the template (in Notion:
   Share → Copy link)». Fetch it.
   - The public template itself (`f7da34ceee6082b39ff88121ab74eeb6`) or a `*.notion.site` address → «this is the
     template, not your copy: open it, Duplicate (top right) into your workspace, then give me the link of the
     copy».
   - Not a page, or does not open → say what came back, ask again.
   - The Homepage's content in a synced block whose original lives outside this page (the block URL is not under the
     Homepage id) → stop: «the Homepage still shows the template's synced block — unsync it (⋯ → Unsync all) and
     run me again»; otherwise the walk would land in another workspace.
2. **Walk the Homepage tree, and only it.** Pages: the Homepage; every page it embeds, links or mentions (Company
   Overview, Team Hubs and its hubs, Service Management, SLM, Governance & Standards, Operations, the Knowledge Base
   home…); and the pages those link — two levels below the Homepage. Databases: those embedded in or mentioned on
   any of these pages; a mention that turns out to be a page (e.g. «Marketing Tasks» holding an inline database)
   is a page of the walk. Fetch each page and database **once** (dedupe by id); mentions carry no data source, so
   every database costs a fetch — where the host has subagents, run the walk there and bring back only the table
   (`hosts.md` § Subagents). Never a workspace-wide search by name: the workspace may hold other duplicates of the
   template with the same titles (`config.md` § Rules).
3. **Keep only this duplicate's original databases.** For every database found:
   - **its data source must belong to it.** A linked view (a block that shows another database's source, often
     «… for today», «… waiting for human», «View of …») is not a database of the map: find the database that owns
     the source; that one — never the view — is checked and mapped. A source already seen → skip (dedupe by data
     source), it is not «not recognised»;
   - **ownership:** the owning database's ancestor path contains the Homepage id (compare ids, not titles: the path
     runs through untitled synced blocks and columns, and titles there may be stale) and it is not marked deleted. A
     source owned by another duplicate, by the public template or by a deleted database → list it as «outside this
     template — remove that block in Notion», never map it. Ancestor paths of pages may come back empty; the check is
     for databases only.
4. **Match** database titles (the database's, not the data source's) to map rows by `references/databases.md`
   (normalised, as it says). Two different sources for one row → ask which, unless the row says it takes several.
   Rows of the demo set with no match → one question: link or «none». Original databases that match nothing →
   «not recognised», they stay out of the map; the ones `references/databases.md` § Known, not mapped lists are not
   shown at all.
5. **Reference pages** the same way (`references/databases.md` § Reference pages), among the pages of the walk.
6. **Edition** — `full` when any `full` row was found, else `demo`.

## 4. Confirm
One message, then one question:
- table: map row → title in Notion (linked) / «not in this template»; «not recognised» databases below it;
- edition — `demo`: «product skills only; development, QA, support and operations are not in this template»;
  `full`: «after the map I will set up the roles (development, operations…) with `setup-workstation`»;
- **This product** — a short label proposed from the Homepage title (drop «| Homepage», «[Demo]»), lower case,
  `-` for spaces;
- **Content language** — proposed from the titles and the page text (Cyrillic → `ru`), else the user's language.
Options: «write it», «change the label / language», «a database is wrong» (then which, and the right link).

## 5. Write the map
1. Render `<base root>/templates/notion-itsm.md.template`:
   - each found row → `collection://<id>`; a row not found → **delete the row** (no row = absent for the skills);
   - reference pages → their URLs; a page not found → delete its row;
   - the `Workspace:` line and § Scope: `This product`, `Homepage`, `Template edition`, `Content language`;
     `GitHub org` and `docs repo` — delete both rows for `demo`; for `full` set them to `—`: `setup-workstation`
     asks for them and adds the rest of the full template's § Scope;
   - first line of the file: `<!-- Written by /<base>:setup on <YYYY-MM-DD> from <Homepage URL>. Re-run it to
     rescan; edits by hand are overwritten. -->`
2. `<project>/.startup/notion-itsm.md` exists → copy it to `notion-itsm.md.bak` first.
3. Write the file. Check: `grep -n "{{" <project>/.startup/notion-itsm.md` is empty; every written data source
   opens with a fetch. A source that does not open → say which, do not leave a broken map (restore the `.bak` or
   delete the new file), stop.
4. **Same Homepage in a neighbour folder** — `grep -l "<Homepage URL>" <project>/../*/.startup/notion-itsm.md`
   finds a folder other than `<project>` → warn: «<folder> is already linked to this workspace; two folders on one duplicate share
   its records». Nothing to change unless the person says so.
5. `full` → go on with `setup-workstation` of this plugin in the same session (it reads this map), passing the
   access file path if the person gave one. `demo` → done.

## 6. Check (the map is already here)
1. Read § Scope `Homepage`. The person gave another Homepage link → ask: relink this folder to it (§ 3 with
   that link, then § 5 overwrites) or keep the current one.
2. Fetch every data source of the map (in parallel). Any that does not open → name it; offer to rescan (§ 3–5).
3. Walk the Homepage tree again (§ 3.2–3.4). Rows found now that the map lacks (e.g. the duplicate grew into the
   full template) → show them and offer to rewrite the map (§ 4–5); the edition may change to `full` → then
   `setup-workstation`.
4. Nothing changed → say «the project is set up» in one line and go to What's next.

## Guardrails
- Read-only in Notion. Never write into the template itself or into another project's `.startup/`.
- Never guess an ID and never look a database up by name in the whole workspace.
- Never install a plugin without the person's «yes»; never uninstall one.
- Re-running is safe: § 6 checks first and rewrites only after confirmation.

## What's next — mandatory handoff
`handoff.md` (plugin root). Artifacts: `<project>/.startup/notion-itsm.md` (edition, how many databases mapped,
which are absent); plugins installed. Next steps for `demo`: `[skill: product-start]` (`/<product plugin>:product-start`)
in this folder — the first thing a founder runs; «open a new session first» if a plugin was installed. For another
project or hypothesis: «duplicate the template again, make a new folder, run `/<base>:setup` there». For `full`:
the handoff of `setup-workstation`.

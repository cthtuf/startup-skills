---
name: setup
description: Link this folder to a duplicate of the Startup with AI Dev Notion template — takes the Homepage link of the duplicate (finds its databases and saves the map to `.startup/`) or the product's docs repository (owner/name or clone URL; takes the map from it); with the full version of the skills the map lives in the product's docs repository (taken from it, or the repository is created from startup-docs), then offers to set up the workstation by roles. Once per project, in its folder; re-run to check or rescan. Activates on «настрой проект», «подключи шаблон», «новый проект», «сетап», «подключи Notion»; "setup", "link the notion template".
argument-hint: "[Homepage link of your Notion duplicate, or the product's docs repository: owner/name or clone URL] [path to the access file — full version only]"
---

# Set up a project

> **Secrets.** Keep secret values out of tool output and chat. A confirmed exposure requires an
> **Incidents** record with `Type = Security` in the project's mapped Notion database. Follow
> [Secret handling and exposure](../../secret-handling.md) before further work.

> **Language.** Talk to the user in the user's language: questions, options, drafts and the "What's next" block. Section and field names quoted in this file are canonical; render them in the user's language unless they are database properties or values.

One run = one project = the folder this session runs in + one duplicate of the «Startup with AI Dev» Notion
template. The person installs the plugins once and runs this skill in every new project's folder; the skills
then read the project's map from `.startup/` (`config.md`, plugin root). The person may be a founder who has never
opened a terminal: short steps, one question at a time, `hosts.md` § Questions.

**This skill only reads Notion.** It writes nothing there and nothing outside `<project>/.startup/` and, with the
full version of the skills, the product's docs repository (§ 3) — and only after the person's «yes»; the same for
installing a plugin.

## 0. Where am I
- `<base root>` — this plugin's root (two levels above this skill); `<base>` — `name` in its
  `.claude-plugin/plugin.json`; `<market>` — `bash <base root>/scripts/role-plugins.sh market <base>`; its
  `marketplace.json` — `bash <base root>/scripts/role-plugins.sh manifest <market>`. Codex: `<market>` is the
  marketplace the person added (`hosts.md`).
- `<project>` = the current folder. The home folder or `/` → stop: «make a folder for this project (e.g.
  `~/Projects/<name>`), open the session there and run me again».
- `<workspace>` — the parent folder of `<project>` (where the repository clones live, next to the product folders).
- **Skills edition** — `bash <base root>/scripts/role-plugins.sh edition <marketplace.json>`: `full` when the person
  can install a role plugin beyond the product one (development, operations…), else `demo`. Codex: `full` when the
  person's `/plugins` lists such a plugin of `<market>`. Not to be confused with the **template edition** (§ 4.6) —
  which databases the Notion duplicate has.
- **Arguments** — each one, in any order, is one of:
  - **a Homepage link** — a Notion URL (`notion.so`, `notion.site`) or a bare 32-hex page ID → § 4.1 uses it;
  - **a docs repository** — `owner/name`, `https://github.com/<owner>/<name>[.git]`, `git@…:<owner>/<name>.git` or
    any other clone URL (Forgejo, GitLab: `https://<host>/<owner>/<name>[.git]`) → § 3 takes it as the answer to
    its question (step 2); normalise a GitHub link to `owner/name`;
  - **an access file** — a path to an existing file (`access-<product>-<login>.env`) → passed on to § 8.
  Both a Homepage link and a docs repository → the docs repository wins (its map is the product's); say that the
  link is not used. A docs repository with skills `demo` → say docs repositories need the full version and go on
  with the Homepage link (ask it if not given). Something that is none of these → ask what it is.
- Look the map up as `config.md` § Lookup says and note **where** it was found; `<project>/.startup` may be a link
  into a docs repository clone (§ 3) — then the map is that repository's.

## 1. Pick the mode
| Map found | Mode |
|---|---|
| `<project>/.startup` is a link into a docs repository clone | **Check** — § 7 |
| `<project>/.startup/notion-itsm.md` (a folder of its own) | skills `demo` → **Check** — § 7; skills `full` → say the map is local only and offer to move it into the product's docs repository (§ 3; no rescan: the map is copied; a docs repository given as an argument is the target — its own map wins, § 3.4); «not now» → **Check** |
| `.startup/` of a parent folder | say which folder and project (`This product`); ask: work in that project (nothing to do, stop) or link this folder to another duplicate (§ 2) |
| `$STARTUP_CONFIG_DIR` | say the map is the team's (the variable points to it); skills `full` → § 8; the person wants this folder linked to their own duplicate instead → § 2 |
| the plugin root (a fork's map) | skills `demo` → say the map is the team's; the person wants this folder linked to their own duplicate instead → § 2. Skills `full` → **not this project's map**: a company fork's file is at most a default for folders not linked yet, and one install serves many products — say so in one line and go on as **New project** (§ 2, § 3) |
| none | **New project** — § 2, then skills `full` → § 3, `demo` → § 4 |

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

## 3. The product's docs repository (skills `full` only)
With the full version the map is the product's, not one person's: it lives in `.startup/` of the product's docs
repository (plans, requirements, the doc bot — `cthtuf/startup-docs`), and `<project>/.startup` is a link to it.
Everyone who joins the product takes the map from there; the docs repository is set up by someone who has the
context, so **when it has a map, never ask for a Homepage link and never rescan it**.

`<base root>/company.conf` — optional, committed by a company's fork of the plugins (lines `KEY=value`, read
without `source`): `GITHUB_ORG` (where product docs repositories are created), `DOCS_UPSTREAM` (`owner/name` of the
company docs, which product docs fork), `DOCS_REPOS` (space-separated `owner/name` or clone URLs of the products'
docs repositories, offered in step 1). Upstream ships none.

1. **A docs repository was given** as an argument (§ 0) → it is the answer: step 2 with it, no question. Else
   **ask one question:** «Does the product already have a docs repository?» Options: each clone in `<workspace>`
   that has `.startup/notion-itsm.md` (`ls <workspace>/*/.startup/notion-itsm.md`, shown as `owner/name` of its
   `origin`) and each repository of `DOCS_REPOS` in `<base root>/company.conf` (below) not cloned yet;
   «yes — `owner/name`, or its clone URL when it is not on GitHub (Forgejo)»; «no — create it». Never pick one
   for the person by the folder's name.
2. **It exists.** `gh repo view <owner/name>` passes (a clone URL — `GIT_TERMINAL_PROMPT=0 git ls-remote <url>`); no
   access → stop: «ask the owner for access to <owner/name> and run me again». Clone it into `<workspace>/<name>`
   (`git clone`); an existing clone → `git pull --ff-only` (its `origin` must be that repository; another one → ask).
   - **`.startup/notion-itsm.md` is there** (no `{{`) → link it (step 4) and check that every data source of it
     opens (§ 7.2). No link, no walk, no question about databases. A source that does not open → name it and say
     «the map in <owner/name> is out of date — ask its owner, or rescan it here (§ 4–6, the change goes to a PR)».
     Then § 8.
   - **No map there** — the repository is not linked to Notion yet: § 4–6 (they ask the Homepage link) write the
     map into `<workspace>/<name>/.startup/`, then step 4 and a PR (step 5).
3. **It does not exist — create it from the docs template.** First § 4–5 (the Homepage link, the walk, the
   confirmation): the name needs `This product`. Then one question, with proposals:
   - **upstream** — `DOCS_UPSTREAM` of `<base root>/company.conf` (a company's fork of the plugins names its docs
     fork there: product docs fork the company docs, `FORKING.md` of startup-docs); else `platform docs repo` of a
     map committed at `<base root>/notion-itsm.md` (older forks), when set and not `—`; else `cthtuf/startup-docs`;
   - **owner** — `GITHUB_ORG` of `company.conf`, else `GitHub org` of that committed map, else one of
     `gh api user/orgs --jq '.[].login'` or the person's login (`gh api user --jq .login`);
   - **name** — `<This product>-docs`; **private** (default) or public.
   On «yes»:
   - private — a fork of a public repository cannot be private, so (`FORKING.md` § 1, the second way):
     `gh repo create <owner>/<name> --private`, `git clone` it into `<workspace>/<name>`, `git remote add upstream
     https://github.com/<upstream>.git`, `git pull upstream main`, `git push -u origin main`;
   - public — `gh repo fork <upstream> --org <owner> --fork-name <name> --clone=false` (no `--org` for the person's
     own account), clone, `git remote add upstream …`; GitHub refuses (the owner already has a fork in this network)
     → the private way.
   No right to create a repository there → keep the map in `<project>/.startup/` (§ 6 writes it there) and say:
   «ask the owner of <owner> to create <owner>/<name> from <upstream>, then run me again — I will move the map».
   Then § 6 writes the map into `<workspace>/<name>/.startup/`, step 4 links it, step 5 commits.
4. **Link.** `<project>/.startup` → `<workspace>/<name>/.startup`: `ln -s ../<name>/.startup .startup` in
   `<project>` (relative, so the pair can move together). A `.startup/` folder already there (a local map, mode
   table) → copy its files into the clone's `.startup/` first (only those the clone lacks; the clone's win), rename
   the folder to `.startup.local-<YYYY-MM-DD>`, then link. Check: `config.md` § Lookup finds
   `<project>/.startup/notion-itsm.md`. Codex and Windows without symlinks → set `STARTUP_CONFIG_DIR` to the clone's
   `.startup` for this project instead, and say so.
5. **Commit.** In the clone: a repository created in step 3 → commit `.startup/` to `main` and push (nothing to
   review yet). An existing one → branch `setup/notion-map-<YYYY-MM-DD>`, commit, push, PR
   (`gh pr create --title "Link the docs repository to Notion (.startup/)"`; on Forgejo the person opens it at the
   link `git push` printed). Say: «until it is merged, only this folder sees the map». § Scope of the map: `docs repo`
   = `<owner>/<name>`, `platform docs repo` = the upstream when it is a company's docs (not `cthtuf/startup-docs`),
   else `—`; `GitHub org` = `<owner>`.

## 4. Find the databases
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
6. **Template edition** — `full` when any `full` row was found, else `demo`.

## 5. Confirm
One message, then one question:
- table: map row → title in Notion (linked) / «not in this template»; «not recognised» databases below it;
- template edition — `demo`: «product skills only; development, QA, support and operations are not in this
  template»; `full`: «all roles can work with it»;
- **This product** — a short label proposed from the Homepage title (drop «| Homepage», «[Demo]»), lower case,
  `-` for spaces;
- **Content language** — proposed from the titles and the page text (Cyrillic → `ru`), else the user's language.
Options: «write it», «change the label / language», «a database is wrong» (then which, and the right link).
The map goes to `<map dir>`: the docs repository clone's `.startup/` with skills `full` (§ 3), else
`<project>/.startup/`.

## 6. Write the map
1. Render `<base root>/templates/notion-itsm.md.template` into `<map dir>/notion-itsm.md` (§ 5):
   - each found row → `collection://<id>`; a row not found → **delete the row** (no row = absent for the skills);
   - reference pages → their URLs; a page not found → delete its row;
   - the `Workspace:` line and § Scope: `This product`, `Homepage`, `Template edition`, `Content language`;
     `GitHub org`, `docs repo` and `platform docs repo` — the values of § 3.5 with skills `full`; else delete the
     three rows for template `demo` and set them to `—` for template `full` (`setup-workstation` asks for them and adds the rest of the full
     template's § Scope);
   - first line of the file: `<!-- Written by /<base>:setup on <YYYY-MM-DD> from <Homepage URL>. Re-run it to
     rescan; edits by hand are overwritten. -->`
2. `<map dir>/notion-itsm.md` exists → copy it to `notion-itsm.md.bak` first (in a docs repository clone the
   history is git: no `.bak`, the change goes to a PR — § 3.5).
3. Write the file. Check: `grep -n "{{" <map dir>/notion-itsm.md` is empty; every written data source
   opens with a fetch. A source that does not open → say which, do not leave a broken map (restore the `.bak` or
   delete the new file), stop.
4. **Same Homepage in a neighbour folder** — `grep -l "<Homepage URL>" <workspace>/*/.startup/notion-itsm.md`
   finds a folder other than `<project>` and other than the docs clone of § 3 → warn: «<folder> is already linked
   to this workspace; two folders on one duplicate share its records». Nothing to change unless the person says so.
5. Skills `full` → back to § 3.4 (link, commit), then § 8. Skills `demo` → done.

## 7. Check (the map is already here)
**The map is a docs repository's** (`.startup` is a link into a clone) → a docs repository given as an argument
that is not this clone's `origin` → ask: relink this folder to it (§ 3.2, the current link is replaced) or keep
the current one. Then `git pull --ff-only` in the clone, then step 2 only: the repository's owner keeps it. A Homepage link the person gives is not used to relink — say «the map
of <owner/name> points to <Homepage>; to change it, rescan here (§ 4–6) and the change goes to a PR (§ 3.5)», and
do that only on «yes». Then § 8.

1. Read § Scope `Homepage`. The person gave another Homepage link → ask: relink this folder to it (§ 4 with
   that link, then § 6 overwrites) or keep the current one.
2. Fetch every data source of the map (in parallel). Any that does not open → name it; offer to rescan (§ 4–6).
3. Walk the Homepage tree again (§ 4.2–4.4). Rows found now that the map lacks (e.g. the duplicate grew into the
   full template) → show them and offer to rewrite the map (§ 5–6).
4. Nothing changed → say «the project is set up» in one line; skills `full` → § 8, else What's next.

## 8. The workstation (skills `full`)
One question (`hosts.md` § Questions): «Set up your workstation for this product now?» — multi-select of the roles
(`roles.md` § Roles: `developer`, `qa`, `po`, `marketing`, `support`, `devops`) and «later». Template `demo` →
offer only `po` and say that development, QA, support and operations need the full template.
- Roles chosen → go on with `setup-workstation` of this plugin in the same session with these roles (its § 1 does
  not ask them again) and the access file path if the person gave one.
- «Later» → in What's next: «when you need it: `/<base>:setup-workstation` in this folder».

When this run publishes a map PR, follow `handoff.md` § Own the PR through review before the final handoff. If the forge only prints a creation link and opening the PR requires the owner, ask for the PR URL and resume monitoring as soon as it exists.

## Guardrails
- Read-only in Notion. Never write into the template itself or into another project's `.startup/`.
- Never guess an ID and never look a database up by name in the whole workspace.
- Never install a plugin without the person's «yes»; never uninstall one.
- Re-running is safe: § 7 checks first and rewrites only after confirmation.
- A docs repository: never push to its `main` except the first commit of a repository created in § 3.3; never
  overwrite its map without a PR; never create a repository without the person's «yes».

## What's next — mandatory handoff
`handoff.md` (plugin root). Artifacts: `<project>/.startup/notion-itsm.md` (template edition, how many databases
mapped, which are absent; with skills `full` — the docs repository, created or taken, and the PR if any); plugins
installed. Next steps for `demo`: `[skill: product-start]` (`/<product plugin>:product-start`)
in this folder — the first thing a founder runs; «open a new session first» if a plugin was installed. For another
project or hypothesis: «duplicate the template again, make a new folder, run `/<base>:setup` there». Skills `full`:
the handoff of `setup-workstation`, or «later» of § 8.

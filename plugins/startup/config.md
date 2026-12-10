# Project config — where a skill finds `notion-itsm.md` and `extensions.md`

One install of the plugins serves any number of projects. A project is a folder on the person's machine plus one
duplicate of the «Startup with AI Dev» Notion template; the base plugin's `setup` (`/<base>:setup`, § Plugin names) links the
two by writing the project's files into `<project folder>/.startup/`:

| File | What | Required |
|---|---|---|
| `notion-itsm.md` | the map of this project's Notion: database → data source, reference pages, § Scope (product label, Homepage, template edition, content language) | yes |
| `extensions.md` | the project's recipes and stack profile | no — none means the generic path only |
| `components.md` | the product's repositories (development and operations) | for `startup-dev` / `startup-ops` |
| `access.conf` | values of the access scripts: registries, Langfuse, infra (`access.md` § Fork config of the ops plugin) | only when access bundles are issued |

Wherever a skill, a hook or a script names one of these files, it means the file found here, not a file of the
plugin. Shell code finds them with `scripts/project-config.sh` (same rules; a copy in the base plugin and in the role
plugins that run scripts).

## Session line
The base plugin's SessionStart hook (`hooks/project-config-line.sh`) runs § Lookup once and puts one line into the
session: `project config: <folder> (<files found>) — product <This product>`, or `project config: none` when the folder
is not linked. A skill takes the files from that folder as they are:
- **No search.** With the line in the session, do not read this file or look for `.startup/` again; read § Lookup only
  when the line is missing (a host without hooks, the base plugin not installed) or names a file that is not there.
- **Once per session.** A config file already read in this session is not read again by the next skill; read it
  again only when it changed (a merged PR in the docs repository, a re-run of `setup`) or after the conversation
  was compacted and its content is gone.
- `project config: none` → § Lookup step 4: stop before Notion and send the person to `setup`.
- `setup` that has just written or linked `.startup/` names that folder in its handoff; the rest of the session takes
  it from there instead of the line printed at the start.

## Lookup
`notion-itsm.md` decides the place — first hit wins; the other files come from the same place, and a file missing
there is taken from the plugin root (a fork's defaults, e.g. `access.conf`).
1. `$STARTUP_CONFIG_DIR/<file>`, when the variable is set (a team that keeps the map in a repository).
2. `.startup/<file>` in the project folder (the session's folder; hooks get it as `$CLAUDE_PROJECT_DIR`), then in each
   parent folder, up to and including the home folder. With the full version of the skills `.startup` is a link to
   `.startup/` of the product's docs repository clone (`setup` § 3): the whole team reads one map, and the
   SessionStart hook's `git pull` of the docs repository brings its changes.
3. `<plugin root>/<file>` — the copy a fork of the plugin commits (the older way). With the full version of the
   skills `setup` does not take it for the project's map: one install serves many products, so each product folder
   is linked to its docs repository (`setup` § 3); a fork that moved its maps there commits none.
4. Nothing found:
   - `notion-itsm.md` → stop before any Notion read or write and say: «this folder is not linked to a Notion
     workspace — run `/<base>:setup` here (`$<base>:setup` in Codex) with the link to your template's Homepage».
     In a fork the base plugin may have another name: `setup` of the installed base plugin.
   - `extensions.md` → no recipes; the skill takes the generic path. `components.md`, `access.conf` → the skill or
     script that needs it says which file is missing and where it goes (`.startup/` of the project folder).

A `notion-itsm.md` that still has `{{…}}` placeholders counts as not found.

## Rules
- **IDs only from the map.** Never look a database or a page up by its name in the Notion workspace: one
  workspace may hold several duplicates of the template with the same names, and a search may land in another
  project. A database without a row in the map is absent for the skills (`notion-itsm.md` § «Databases absent in
  this workspace»).
- **A database in the map that does not open** (deleted, moved, no access) → stop, name it and say «run
  `/<base>:setup` here again — it rescans the template». Never fall back to a search.
- **Say which project.** Before the first write to Notion, name the project (`notion-itsm.md` § Scope
  `This product`) in one line, so the person sees where the records go.
- **Only `setup` and `setup-workstation` write `.startup/`.** Other skills read it and never edit it. In a docs
  repository every change of the map is a PR.
- **No secrets.** `.startup/` holds IDs and links only. A folder of its own (skills `demo`) may be committed when
  the project folder is a repository; a link into a docs repository clone (skills `full`) is not committed — the
  map is versioned in the docs repository, and each person's `setup` makes the link.

## Plugin names
These texts use the upstream names: the base plugin `startup` and the role plugins `startup-product`,
`startup-product-ops`, `startup-dev`, `startup-ops`. A fork renames them (`name` in `plugin.json`: `acme`,
`acme-dev`, …), and a command is `/<plugin name>:<skill>` (`$<plugin name>:<skill>` in Codex). `<base>` stands for
the installed base plugin's name — the plugin that has `setup` (`startup` upstream, `acme` in a fork named `acme`), and
`<base>-dev` and the like for its role plugins. Whenever you name a command or a plugin to the person, use the name
installed in this session (the skill list shows it: `acme:setup` → `/acme:setup`), never the upstream one:
`/startup:setup` does not exist in a fork. When the installed name is unknown, say «`setup` of the base plugin».

## Shared file
This file is copied into every plugin of the set (a plugin reads files only from its own root). The source is
`plugins/startup/config.md` in `startup-skills`; change it there and copy it to the other repositories in the same
change.

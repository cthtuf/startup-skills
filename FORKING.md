# Forking startup-skills

Instructions for a person or an agent asked to fork this repository for a product, or to sync such a fork with upstream.

## Create a fork

> **No fork needed to use the skills.** Install the plugins once and run `/<base>:setup` in a folder per project:
> it links the folder to any duplicate of the Notion template (`config.md`). Fork when the product needs its own
> command prefix, its own skills (§ Recipes), the private plugins under its own organization, or its own pace of
> upstream changes.


The Startup with AI Dev set is **five skills repositories and a docs repository**; a product forks every one it uses and keeps each fork in
its own GitHub organization. Upstream holds only logic and templates — **no product names, domains or IDs**;
everything product-specific lives in fork-owned files, committed in the fork (the marketplace installs a plugin
as a git clone, so an uncommitted file is not in the installed plugin). Upstream never commits these files,
so syncing upstream → fork does not conflict on them.

| Repository | Access | Fork it when |
|---|---|---|
| `startup-skills` | public | always — it is the marketplace and the base plugin |
| `startup-product` | public | the product has a founder / product owner working with agents |
| `startup-product-ops` | by agreement | the product is live: testing, support, marketing |
| `startup-dev` | by agreement | engineers + agents develop the product |
| `startup-ops` | by agreement | you run your own infrastructure and on-call |
| `startup-docs` | by agreement | with `startup-dev` / `startup-ops`: plans gate, requirements mirror, architecture canon, PR review bot — forked by its own `FORKING.md` |

Order: fork the role repos first, then `startup-skills`, and point its `.claude-plugin/marketplace.json`
at your forks (`"repo": "<org>/<fork>"`); delete the entries of repos you did not fork.

Common to every fork (do it in each one):

1. `git remote add upstream <url of the repository you forked>` — keep the fork syncable; upstream is whatever you forked, nothing else.
2. Notion: duplicate the «Startup with AI Dev» template ([public demo](https://gifted-profit-a25.notion.site/Startup-with-AI-Dev-Demo-Homepage-f7da34ceee6082b39ff88121ab74eeb6); the full template comes with access to the private repositories) into the product's teamspace (unsync synced blocks first,
   otherwise edits in the product change the template).
3. `extensions.md` at the plugin root, from `templates/extensions.md.template`: the skills your product adds
   (§ Recipes) and its stack (§ Stack profile). Nothing to add → keep the empty table.
4. `notion-itsm.md` at the plugin root, from `templates/notion-itsm.md.template` (in this repository:
   `plugins/startup/templates/notion-itsm.md.template`; optional — without it each person runs `/<base>:setup`,
   which writes the same file into their project's `.startup/`): the data source ID of every
   database, `{{homepage_url}}`, `{{edition}}` (`full` or `demo`), `{{docs_repo}}` and `{{platform_docs_repo}}` (`—` if none), `{{page_url}}` of the reference pages, `{{content_language}}` (`ru` for a
   Russian-speaking team). One filled file is the same in every fork — copy it, don't fill it five times.
5. `.claude-plugin/plugin.json` → `name` is the command prefix (`/startup-product:product-start`). Renaming it
   (`acme-product`) is allowed; then rename the entry in your `marketplace.json` too. Keep the suffix (`-product`,
   `-product-ops`, `-dev`, `-ops`): the base plugin's `setup-workstation` picks the plugins of a role by it
   (`roles.md` § Plugins in `startup-skills`).
6. `LICENSE` stays as is; keep the author attribution in the README (see § License).
7. Check: `grep -rn "{{" notion-itsm.md extensions.md .claude-plugin` is empty.



Fork-owned in `startup-skills`: `extensions.md`, `.claude-plugin/marketplace.json` (your forks, your marketplace name and owner),
`plugins/startup/notion-itsm.md`, `plugins/startup/company.conf`, `templates/project-settings.json` (your marketplace repo).

**A company serving several products** commits no `notion-itsm.md`: each product's map lives in `.startup/` of its
docs repository and `/<base>:setup` links the product folder to it. It commits `plugins/startup/company.conf`
instead, so `setup` proposes the right place for a new product's docs repository:

```
GITHUB_ORG=<org>
DOCS_UPSTREAM=<org>/<company>-docs
DOCS_REPOS=<org>/<product-a>-docs <org>/<product-b>-docs https://<forgejo host>/<org>/<product-c>-docs.git
```

## Sync with upstream

Run regularly, in each fork (role forks first, `startup-skills` last — its marketplace must not point at a fork
that is not synced yet):

```bash
git fetch upstream && git checkout -b sync/upstream-$(date +%F) origin/main
git merge --no-ff upstream/main      # merge, never rebase or force-push
```

Conflicts are resolved **by meaning, file by file** — never with a blanket strategy (`-X ours`, `-X theirs`,
`merge=ours` in `.gitattributes`): both sides carry useful changes, and a blanket rule silently drops one of them.
The agent doing the sync reads both versions of every conflicted file and merges them:

- **fork-owned files** (`notion-itsm.md`, `extensions.md`, `components.md`, `REVIEW.md`, the review `contract.md`,
  `plugin.json` `name`, `marketplace.json` entries — the list in § Create a fork): keep the fork's **values** (IDs,
  URLs, names, its recipes), take the upstream's **structure** (a new database row, a new key, a new section,
  reworded rules). These files may change upstream even without a conflict — after every merge compare them
  with the upstream copy (`git diff HEAD upstream/main -- <file>`) and port new structure the merge did not bring;
- **skills and shared docs** both sides changed (the fork extended a skill, upstream improved it) — keep both:
  upstream's change plus the fork's extension on top. If they contradict each other, stop and ask a human, showing
  both versions and a proposed merge;
- `README.md` — take upstream, then put the fork's own description back;
- skills the fork **added** (its own folders under `skills/`, listed in `extensions.md` § Recipes) — upstream
  has no such folders, nothing to resolve; a folder of the same name appearing upstream → stop, a human decides;
- a skill listed in `extensions.md` § Recipes that **upstream deleted** (it moved out of upstream into forks that
  need it) — the merge would delete it here too: before committing the merge restore it,
  `git checkout HEAD -- skills/<name>`, and from then on it is the fork's own skill;
- a fix that is useful beyond this fork — propose it upstream as a PR too, so the next sync has less to merge.

Write in the sync PR body how each conflicted file was resolved. Follow the plugin's `handoff.md`
§ Own the PR through review until the sync PR merges.

Check: `grep -rn "{{" notion-itsm.md extensions.md .claude-plugin` is empty, `claude plugin validate .` passes, `handoff.md`,
`hosts.md` and `config.md` are identical across the product's forks. Open a PR into `main` and merge it; nothing to deploy —
`autoUpdate` picks up the new `main` on the next session start.

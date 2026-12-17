---
name: setup-workstation
description: Set up a person's workstation for THIS product by their roles (the full template; a new project starts with `setup`) — installs the role plugins, then applies the owner's access file, private registries, docs and connectors; run in the product folder. Activates on «настрой рабочее место», «настрой мне окружение», «у меня файл доступа»; "setup workstation".
argument-hint: "[path to the access file] — without an argument it asks"
---

# Set up the workstation for this product

> **Secrets.** Inspect secret-bearing inputs locally and emit only safe metadata. Use the examples in
> [Secret handling](../../secret-handling.md#read-secret-bearing-inputs) for tfvars and other formats. A confirmed exposure requires an
> **Incidents** record with `Type = Security` in the project's mapped Notion database. Follow
> [Secret handling and exposure](../../secret-handling.md) before further work.

> **Language.** Talk to the user in the user's language: questions, options, drafts, text written to Notion / PRs and the "What's next" block. Section and field names quoted in this file are canonical; render them in the user's language unless they are database properties or values.

One run = one product = one folder: the folder this session runs in. Roles and the plugins of each role —
`roles.md` (base plugin root); the bundle format and where every value goes — `access.md` of the ops plugin (the
script does it, the person never needs to read it). Host differences — `hosts.md`. In the user's language, short,
one step at a time. This skill lives in the base plugin, which every role installs first; the base plugin has no
`bin/`, so everything that needs `bin/forge` or the access scripts runs from an installed role plugin (§ 2).

## 0. Where am I
- `<base root>` — this plugin's root (two levels above this skill); `<base>` — `name` in its
  `.claude-plugin/plugin.json`. `<market>` — `bash <base root>/scripts/role-plugins.sh market <base>` (the
  `<base>@<market>` row of `claude plugin list`); its `marketplace.json` —
  `bash <base root>/scripts/role-plugins.sh manifest <market>` (`~/.claude/plugins/known_marketplaces.json`); its
  repo — the `source` there. Codex: plugins are per user (`~/.codex/config.toml`); `<market>` is the marketplace
  the person added with `codex plugin marketplace add` (`hosts.md`), and `/plugins` lists its plugins.
- Product values — `notion-itsm.md` § Scope: product label, cluster, docs repo, platform docs repo, monitoring
  stacks, `forge host`. Find it by `config.md` (base plugin root) § Lookup: the project's `.startup/` written by
  `setup`, else a fork's copy — at `<role root>` (§ 2) once a role plugin is installed (the role plugins carry the
  full § Scope), before that at `<base root>`. None found → run `setup` of this plugin first: it takes the map
  from the product's docs repository (or creates both) and offers this skill. § Scope rows still `—` → ask the
  person for them in § 1 and write them into `.startup/notion-itsm.md` (only there, never into a fork's file).
- **Where a change of the map goes.** `<product dir>/.startup` is a link into the docs repository clone (`setup`
  § 3) → every write below goes to a branch `setup/workstation-map-<YYYY-MM-DD>` of that clone, pushed, with a PR
  (`gh pr create`; on Forgejo — the link `git push` printed); no `.bak`. A folder of its own → write in place, after
  a `.bak`.
- Product dir = the current folder. It must not be the workspace itself (the folder with the repo clones): if the
  current folder holds `*-docs`/`infra` clones, stop and say "run me from the product folder, e.g.
  `<workspace>/<Product>`". Workspace = `$<PREFIX>_WORKSPACE`, else the parent folder.
- `<PREFIX>` = `notion-itsm.md` § Scope `env prefix` (default `STARTUP`): the prefix of every variable a person sets
  for these plugins (`scripts/env-prefix.sh` of the role plugins).

## 1. Ask once (one question, `hosts.md` § Questions)
- roles (multi-select): `developer`, `qa`, `po`, `marketing`, `support`, `devops` — table in `roles.md` § Roles;
  skip when `setup` § 8 passed them;
- the access bundle: path to `access-<product>-<login>.env` from the owner, or "not yet";
- for `developer`: UI work by mockups (Figma)?
No bundle while a role needs one → finish everything else, then say exactly what to ask the owner for
("ask the owner for the access file for <product>, roles: …" — the owner runs `access-bundle`) and that this skill
must be run again with the file.

## 2. Plugins by role
`bash <base root>/scripts/role-plugins.sh plan <marketplace.json> <roles>` — one line per role plugin of this
marketplace, `want` or `other`, by `roles.md` § Plugins (roles add up; names matched by suffix).
- **Claude Code.** Installed ones — `claude plugin list --json` rows `<name>@<market>` of this folder
  (`projectPath`) or of user scope; skip them. Each missing `want`:
  `claude plugin install <name>@<market> --scope project`, run in the product dir. A plugin the person has no
  access to (a private repo) fails → say "ask the owner for access to <name>" and go on with the rest.
- **Codex.** No install command (`hosts.md`): show the `want` names, the person installs them in `/plugins`, wait for
  "done". They are per user, so they also show up in other products' folders.
- `other` plugins that are installed and enabled here: offer to disable them in this folder
  (`claude plugin disable <name>@<market> --scope project`) — after "yes" only, never uninstall. Codex: mention
  them, change nothing (a per-user switch would affect every product).
- `<role root>` = `bash <base root>/scripts/role-plugins.sh root <market>` (Codex — add `--host codex`): the root of
  an installed role plugin with `bin/forge` and the access scripts. The steps below run `bin/forge` and `scripts/…`
  from there; this works right after the install, before any reload. Exit 3 (none: every install failed, or only
  `*-product` is there) → do § 3 without the Forgejo and `forge` parts, skip § 4, and say which plugin is missing.
- Tell the person: the new plugins' skills (monitors, `dev-*`…) load in a new session or after `/reload-plugins`;
  running this skill again continues where it stopped.
- **Complete the project's map** (only when it is `<product dir>/.startup/notion-itsm.md` — a folder of its own or
  the docs repository's, § 0; a fork's file is the fork's business). The role plugins' template `<role root>/templates/notion-itsm.md.template` has more
  than the base one. Merge it into the map:
  - **§ Scope** — take the template's section (its heading, prose and every key) in place of the map's; carry over
    the map's values (`This product`, `Content language`…) and keep its `Homepage` and `Template edition` rows right
    after `This product`;
  - **sections the map lacks** (Platform, Access register, Link model (operations), Link model (support)…) — add them;
    leave out Product docs repos (only for a fork serving several products);
  - **values nobody gave yet** — `—`, also in the prose of an added section (`{{product}}` → `This product`); a
    database row whose data source nobody gave (Platform Incidents / Problems, Platform Assets / ACM) → leave the row
    out: absent for the skills. Never leave a `{{…}}`: a map with placeholders counts as missing (`config.md`).
  Then ask the person, in one question, the values the roles chosen in § 1 need (`GitHub org`, `docs repo` and
  `platform docs repo` for everyone; `forge host` / `forgejo repos` if the product is on Forgejo; `Cluster` for
  `devops`); a value they do not know → `—` and «ask the owner». The product's `components.md` and the owner's
  `access.conf` go into `<product dir>/.startup/` too (the owner sends them with the access file; a missing one is
  named in the handoff).
  The write goes where § 0 says (a PR in the docs repository).

## 3. Base (every role)
1. GitHub (every repo not on Forgejo, `forge.md` at `<role root>`): `gh auth status` and `gh repo view <docs repo>` pass (a docs repo on
   Forgejo → any GitHub repo of the org); else **[human]** `gh auth login`, `gh auth setup-git`.
   Forgejo (only when § Scope has `forge host`; the account comes from the owner's `access-bundle`): **[human]** first
   login at `https://<forge host>` with the password from the password manager → new password → Settings → Security →
   two-factor (TOTP) → Settings → Applications → Generate token `<base>-<machine>` with scopes `write:repository`,
   `write:issue`, `read:user`, `read:organization`, pasted into `~/.config/<prefix>/forge-token` (`<prefix>` =
   `<PREFIX>` in lower case; `<PREFIX>_FORGE_TOKEN_FILE` points elsewhere). The agent creates that file empty
   (`install -m 600 /dev/null …`, skip if it exists), never reads it back, waits for "done", then:
   - credential helper — git reads the same file, no second copy of the token:
     `git config --global credential.https://<forge host>.helper '!f() { echo username=<login>; echo "password=$(cat ~/.config/<prefix>/forge-token)"; }; f'`;
     check without a prompt:
     `GIT_TERMINAL_PROMPT=0 git -c core.askPass= ls-remote https://<forge host>/<org>/<first of forgejo repos>.git HEAD`
     (empty `forgejo repos` → skip);
   - `bash <role root>/bin/forge --forge forgejo user` prints the login;
   - write access: `bash <role root>/bin/forge api GET repos/<org>/<first of forgejo repos> | jq .permissions.push`
     → `true`; `false` → the person is not in the team: ask the owner;
   - commit identity: `bash <role root>/bin/forge --forge forgejo api GET user | jq -r .email` equals
     `git config --global user.email`; else ask the person to set that e-mail in git, or add the git one in Forgejo →
     Settings → Emails.
   No account yet → "ask the owner for a Forgejo account (access-bundle)" and go on. Needs `jq` and `curl`.
2. `<product dir>/.claude/settings.json` (Claude Code; merge with `jq`, keep other keys, validate):
   `env.<PREFIX>_WORKSPACE=<workspace>`; `extraKnownMarketplaces` of this marketplace with `autoUpdate: true` — source
   `{"source": "git", "url": "$(bash <role root>/bin/forge clone-url <marketplace repo>)"}` when the marketplace repo
   is on Forgejo (`forge backend <marketplace repo>`), else `{"source": "github", "repo": "<marketplace repo>"}`; the
   entry of the same name is replaced, and the Forgejo credential helper of step 1 must pass first;
   `humanizer-ru` installed `--scope project` and enabled; every other product's plugin and a user-scope plugin of
   the platform (the company-level fork) disabled here unless this product is the platform; the role plugins of § 2
   stay as § 2 left them. Codex: plugins are per user — nothing to write here (`hosts.md`).
3. Clone into the workspace (not into the product dir): `<docs repo>` (usually there already: `setup` § 3), and
   `<platform docs repo>` if different —
   `git clone "$(bash <role root>/bin/forge clone-url <repo>)"` (GitHub or Forgejo, whichever has the repo);
   an existing clone → `git pull --ff-only`. `devops` also `infra` (the infra repo, `components.md` at `<role root>`).
   Clones of repos that moved to Forgejo: `bash <role root>/scripts/forge-remotes.sh <workspace>` lists clones whose
   `origin` is still GitHub; show them, on "yes" run it with `--fix` (repoints `origin` after checking the Forgejo URL
   answers). `unreachable` → the credential helper or the team (step 1). Repeat after every repo that moves (the
   SessionStart hook warns). PRs, reviews and merges on Forgejo are made by the skills through `bin/forge` with the
   person's token; the person reviews them in the browser (`forge web-url <repo>`/pulls).
4. **[human]** claude.ai → Settings → Connectors: Notion (teamspaces of the product and of the platform), and Grafana Cloud
   unless § Scope says there is no observability stack. Wait for "done", then check they answer.

## 4. Apply the bundle
`bash <role root>/scripts/apply-access-bundle.sh --host <claude|codex> <bundle> <product dir>`. Never `cat`, `source`
or quote the bundle; read only the script's output. Exit ≠ 0 → show the script's message, stop the bundle part. Exit 6 = the fork's `access.conf`
at `<role root>` lacks keys (`access.md` § Fork config of the ops plugin): not the person's to fix — name the keys and
say the fork owner fills them in that role plugin's fork.
After a successful run ask "delete the source file?" and on "yes" run `shred -u <bundle>`.

## 5. Per role
- `developer`, `devops` with `REGISTRY_NPM_*` placed: the script printed `HTTP 200 · HTTP 200` → done; 401/403 → the
  owner has not applied the account yet: say so, re-check later with `bash <role root>/scripts/issue-registry-account.sh --verify
  <bundle>` (before `shred`); after deleting the bundle, in a new terminal: `curl -s -o /dev/null -w "%{http_code}" -H "Authorization: Basic $<P>_NPM_TOKEN" <REGISTRY_NPM_URL>/<REGISTRY_NPM_PROBE>` → `200`
  (values from `<role root>/access.conf`, `<P>` = `REGISTRY_ENV_PREFIX`, default `<PREFIX>`; not
  `npm view` outside a repo: without the repo's `.npmrc` it asks public npmjs).
  Tell the person to open a new terminal (the vars come from `~/.bashrc`/`~/.zshrc`); no bundle keys → "ask the
  owner for a registry account (access-bundle)". Never `poetry config http-basic` (keyring) or a password in `.npmrc`.
- `developer`: git hooks of the service repos. Each clone in the workspace with a `.pre-commit-config.yaml` (e.g. the
  `spec-map` hook that regenerates a service's `spec/MAP.<domain>.md` and `spec/matrix.json` before a commit) →
  `pre-commit install --install-hooks` in it (idempotent: re-running only rewrites the same hook). No `pre-commit` on
  `PATH` → `pipx install pre-commit` (or `uv tool install pre-commit`) after "yes", then the same. The `spec-map` hook
  finds the docs clone next to the service clone (§ 3.3), so no setting is needed; repos cloned later by
  `bin/clone.sh` get their hooks there. A failing install → show its last line and go on.
- `developer`: Figma if asked — `claude mcp add --scope local --transport http figma https://mcp.figma.com/mcp`,
  then **[human]** `/mcp` → figma → authenticate. **[human]** Chrome profile with «Claude in Chrome» for `dev-e2e`.
- `qa`: **[human]** Chrome profile with «Claude in Chrome», signed in to the sandbox account the script printed.
  kubeconfig placed → `kubectl --kubeconfig <path> get pods -n <namespace>` works; offer the alias
  `alias k<product>='KUBECONFIG=<path> kubectl'` in `~/.bashrc`/`~/.zshrc`.
- `po`, `marketing`, `support`: nothing beyond the base and the monitors.
- `devops`: `infra-change/references/workstation.md` of the ops plugin (`<role root>` is the ops plugin when it
  is installed) § 1–4 in order. No `~/.config/sops/age/keys.txt` →
  `age-keygen -o …`, `chmod 600`, show only the `Public key: age1…` line and say "send it to the owner — they will add it
  to `.sops.yaml`". Cloud token placed by the script → `make ENV=<CLOUD_ENV> tf-state-env >/dev/null && echo ok`
  (works only after the owner merged the `.sops.yaml` PR).

## 6. Check (new session in the product dir)
Hook lines `docs repo …` / `platform docs repo …` without `checkout not found` and no `origin of … points at GitHub`; `/plugin` — this product's base plugin, the role plugins of § 2 and
`humanizer-ru` only; `/mcp` — Notion, Grafana Cloud (if any), `langfuse` (if issued), `figma` (if asked) connected;
the agent opens the product's `[XX] Ideas` in Notion; for `developer`/`devops` the registry check of § 5 (if the product has private registries) answers
`200`.

## 7. Monitors of the roles
For each monitor of the roles (`roles.md` § Roles) offer one new-session card (`monitor-start.md` at `<role root>`)
with `/<plugin>:<monitor> setup` in this folder, `<plugin>` — the installed role plugin that has that monitor. A
new session loads the plugins of § 2. Heartbeat credentials missing → the monitor installs without it and says what
to ask for (`monitor-heartbeat.md`).

When this run publishes a map PR, follow `handoff.md` § Own the PR through review before the final handoff. If the forge only prints a creation link and opening the PR requires the owner, ask for the PR URL and resume monitoring as soon as it exists.

## Guardrails
- Values from the bundle never appear in the chat, Notion, a commit or a file inside the product dir.
- Only this product: never touch another product's folder, plugin settings or MCP servers. Never uninstall a plugin.
- Accounts, connectors, Chrome sign-in, passwords — the person does them; the agent waits and checks.
- The Forgejo token is read only by `bin/forge` and the credential helper — never `cat`, echoed or put into a remote URL.
- Re-running is safe: every step checks first and skips what is already done.

## What's next — mandatory handoff
Table: step → done / skipped (why) / waiting for a human; plugins installed / skipped / offered to disable, and
"open a new session or `/reload-plugins`" when § 2 installed any; what to ask the owner for (if there was no file or it
lacked keys); monitor cards; for another product — "repeat in that product's folder with its own file".

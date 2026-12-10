# Agent instructions

## Notion workspace

These skills work best together with the public Notion template **Startup with AI Dev** — https://gifted-profit-a25.notion.site/Startup-with-AI-Dev-Demo-Homepage-f7da34ceee6082b39ff88121ab74eeb6. The skills read and write its databases and pages
(ideas, research, competitors, plans, development tasks, incidents and so on) and never hard-code their IDs: every ID comes
from the project's `notion-itsm.md`, found by `config.md`.

To use the skills — no fork needed:

1. Duplicate the template into your Notion workspace (Duplicate in the top-right corner of the template page). One
   duplicate per project or hypothesis; make as many as you like.
2. Install the plugins once (README § Install), make a folder for the project and run `/<base>:setup` (`<base>` — the installed base plugin's name, `config.md` § Plugin names) there with
   the link to your duplicate's Homepage. It finds the databases and writes the map to `.startup/notion-itsm.md`
   of that folder; the skills read it from there (`config.md`).

A fork (see below) is needed only for your own command prefix or your own skills; a fork may commit
`notion-itsm.md` at the plugin root instead of running `setup`.

Before a skill touches Notion: no map (`config.md` § Lookup) or one with `{{…}}` placeholders → stop and send the
user to `/<base>:setup` — never guess IDs, never look a database up by name and never write into the template
itself.

## Forking and sync

Asked to fork this repository or to sync a fork with upstream — follow [FORKING.md](FORKING.md) step by step.

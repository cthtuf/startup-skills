# Agent instructions

## Notion workspace

These skills work best together with the public Notion template **Startup with AI Dev** — https://gifted-profit-a25.notion.site/Startup-with-AI-Dev-Demo-Homepage-f7da34ceee6082b39ff88121ab74eeb6. The skills read and write its databases and pages
(ideas, research, competitors, plans, development tasks, incidents and so on) and never hard-code their IDs: every ID comes
from `notion-itsm.md` at the plugin root.

To use the skills:

1. Duplicate the template into your Notion workspace (Duplicate in the top-right corner of the template page).
2. Fork this repository (see below) and, while forking, put the data source IDs of **your duplicate's** databases and
   the URLs of its reference pages into `notion-itsm.md` (from `templates/notion-itsm.md.template`).

Before a skill writes to Notion: if `notion-itsm.md` is missing or still has `{{…}}` placeholders, stop and tell
the user to duplicate the template and fill the file — never guess IDs and never write into the template itself.

## Forking and sync

Asked to fork this repository or to sync a fork with upstream — follow [FORKING.md](FORKING.md) step by step.

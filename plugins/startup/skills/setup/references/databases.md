# Databases and pages of the template — how `setup` recognises them

`Map row` is the row name in `notion-itsm.md` (`templates/notion-itsm.md.template`, base plugin root) — write
the data source there. `Title in Notion` is the title the template ships with; `Also` are titles a database may
carry in a fork of the template. `Edition`: `demo` — in the public demo template; `full` — only in the full one.

## Matching a title
Compare the **database** title (not its data source's name) after normalising both sides: drop a leading emoji, a
leading product prefix in square brackets (`[SP] Ideas` → `Ideas`), surrounding spaces and the case. Exact match on
`Title in Notion` or `Also` only — never fuzzy. Linked views and untitled views («View of …») are never matched:
`SKILL.md` § 3.3 resolves them to the database that owns the source. An original database that matches nothing is not
the template's: list it under «not recognised» (unless § Known, not mapped lists it), do not map it.
A row with no match in the Homepage tree → ask the person (one question for all of them, `hosts.md` § Questions):
a link to the database, or «none» (the row stays out of the map = absent).

## Databases

| Map row | Title in Notion | Also | Edition |
|---|---|---|---|
| Ideas | Ideas | | demo |
| Product Tasks | Product Tasks | | demo |
| Product Questions | Product Questions | | demo |
| Product Requirements | Product Requirements | Requirements | demo |
| Decision Log | Decision Log | Decisions | demo |
| Competitive Analysis | Competitive Analysis | Competitors | demo |
| User Research | User Research | | demo |
| Feature Requests | Feature Requests | | demo |
| Clients (CRM) | Corporate Clients | Clients, CRM | demo |
| Meetings | Meetings | | demo |
| Knowledge Base | Knowledge Base | | demo |
| Service Catalog | Service Catalog | Services | demo |
| Standard Operating Procedures | Standard Operating Procedures | SOP, SOPs | demo |
| Roles and Assignments | Roles and Assignments | Roles | demo |
| Responsibilities (RASCI) | Responsibilities | RASCI, RASCI matrix | demo |
| Development Tasks | Development Tasks | Dev Tasks | full |
| QA Test Cases | QA Test Cases | Test Cases | full |
| Release Calendar | Release Calendar | Releases | full |
| Incidents | Incidents | | full |
| Problems | Problems | | full |
| Service Tickets (infra tasks) | Service Tickets | | full |
| Service Alerts | Service Alerts | | full |
| Support Tickets | Support Tickets | | full |
| Content Calendar | Content Calendar | | full |
| Common Customer Questions | Common Customer Questions | | full |
| Help Center | Help Center | | full |
| Customer Support Knowledge Base | Customer Support Knowledge Base | | full |
| Campaign Management | Campaign Management | Campaigns | full |
| Marketing Tasks | Marketing Tasks | | full |
| Asset Library | Asset Library | | full |
| Organizational Enhancements | Organizational Enhancements | | full |
| SLI / SLO | SLI / SLO | SLO, SLI — the full template has two databases: write both sources in the row, `SLI: collection://…, SLO: collection://…` | full |
| SLA | SLA | | full |
| Agent Runs | Agent Runs | | full |
| Changes (Request For Changes) | Changes | Request For Changes, RFC | full |
| Shifts | Shifts | | full |
| Vulnerability Management | Vulnerability Management | Vulnerabilities | full |
| Access Control Matrix | Access Control Matrix | ACM | full |
| Assets | Assets | | full |

**Edition of the duplicate:** `full` when at least one `full` row is found, else `demo`.

## Known, not mapped

Databases of the template that no skill reads; never shown as «not recognised»: Applications (Operations),
Compliance Standards (Compliance Tracker), Security Incidents and Data Classification (pages of the Security &
Compliance Hub), Infrastructure / Security Knowledge Base and Infrastructure Processes (views of Knowledge Base and
SOPs).

## Reference pages

Match by the start of the normalised title: the pages carry a description after a colon
(«📇 Name directory: team, partners, clients, brands»).

| Map row (§ Reference pages) | Title starts with | Where | Edition |
|---|---|---|---|
| Company Overview | Company Overview | linked from the Homepage | demo |
| Name directory | Name directory | Knowledge Base home | full (optional) |
| Official facts | Official facts | Knowledge Base home | full (optional) |

A reference page that is not found → its row stays out of the map; the skills that read it go on without it.

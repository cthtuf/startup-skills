# Hosts: Claude Code and Codex

The skills run in two hosts: **Claude Code** and **Codex**. People use their **desktop apps** (Claude Code in the
Claude desktop app, Codex in the ChatGPT/Codex desktop app); the CLIs are the fallback, mostly for servers. One plugin serves both: Codex reads
`.claude-plugin/marketplace.json` and `.claude-plugin/plugin.json`, `skills/*/SKILL.md` and `hooks/hooks.json`
(it sets `CLAUDE_PLUGIN_ROOT` for hook commands). Where the hosts differ, a skill follows this table and
never assumes one host.

| What | Claude Code | Codex |
|---|---|---|
| Add the marketplace (in the product's folder) | `claude plugin marketplace add <org>/startup-skills` | `codex plugin marketplace add <org>/startup-skills` |
| Install the plugin | `claude plugin install <base>-product@<marketplace> --scope project` (and `<base>@<marketplace>`; upstream `startup-product@startup-skills`) | `/plugins` in the Codex UI → install `<plugin>` (no CLI command; per user — every project sees it, `~/.codex/config.toml`) |
| Run a skill | `/<plugin>:<skill> <args>` | `$<plugin>:<skill> <args>` (`/skills` lists them) |
| Start a session with a skill from the shell | `claude "/<plugin>:<skill> <url>"` | `codex '$<plugin>:<skill> <url>'` — single quotes, or the shell eats `$<plugin>` |
| Headless run | `claude -p "/<plugin>:<skill> <args>"` | `codex exec '$<plugin>:<skill> <args>'` |
| Notion MCP (official, user OAuth) | `claude mcp add --scope local --transport http notion https://mcp.notion.com/mcp`, then `/mcp` → authenticate | `codex mcp add notion --url https://mcp.notion.com/mcp` (the OAuth login starts right away) |
| Other MCP | `claude mcp add --scope local …` | `codex mcp add …` (`~/.codex/config.toml`, or the project's `.codex/config.toml`) |

Skill text names commands in the Claude Code form (`/<plugin>:<skill>`); in Codex type `$<plugin>:<skill>`.

## Questions
Where a skill says `AskUserQuestion`, it means one structured question to the user:
- Claude Code — the `AskUserQuestion` tool (options, multi-select);
- Codex — the `request_user_input` tool when the session offers it; otherwise one plain-text question with numbered
  options, then **stop and wait** for the answer. Never treat silence as consent.

## Subagents
Where a skill offers parallel read-only checks in subagents (Claude Code: `Explore` / `general-purpose`), use the
host's subagents if it has them; otherwise run the checks one after another in the same session. Subagents never
write and never start other skills.

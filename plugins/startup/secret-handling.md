# Secret handling and exposure

## Read secret-bearing inputs

Keep raw credentials out of the session, including tool stdout and stderr, shell tracing, command arguments, and
debug logs. Treat decrypted `*.tfvars`, `*.tfvars.json`, state, plan files, environment files, and access bundles as
secret-bearing. A variable name or Terraform's `sensitive` annotation does not establish that command output is safe.

Choose what the diagnosis needs before reading the input. Search by a known non-secret key or a fixed
pattern. Run the check locally and expose only what is needed, such as presence, a count, or line numbers.
Keep raw file contents, matching lines, nearby lines, and tool errors out of the session.

For line-oriented configuration with one assignment per line, check for a known key in a local file:

```sh
grep -E '^[[:blank:]]*(export[[:blank:]]+)?APP_TOKEN[[:blank:]]*=' ./local.env >/dev/null 2>&1
```

For structured data, use the parser for that format. For example, check for a top-level key in a JSON object:

```sh
jq -es --arg key APP_TOKEN '
  if length == 1 and (.[0] | type) == "object"
  then .[0] | has($key)
  else error("expected one JSON object")
  end
' ./settings.json >/dev/null 2>&1
```

Both commands communicate through the exit status: 0 means found, 1 means absent, and any other status
means the check failed. The text check recognizes assignment-like lines and cannot establish the effective
value of parsed configuration. Adapt the check to the format before relying on its result. For a scan
without a known key, use a local scanner with redaction enabled and project the result to verified safe
metadata before collecting output. When an authorized command needs the value, pass it locally through
the tool's supported mechanism with tracing disabled. Report only the outcome.

Capture Terraform plan output before it reaches the session. Build excerpts from allowlisted metadata such as
action counts and safe resource identifiers, and check them before posting in Notion, chat, or a PR. Keep raw
Terraform stdout and stderr, saved plan files, and `terraform show -json` out of those surfaces.

## If a secret appears in the session

1. Stop the command or workflow that is exposing it. Tell the user promptly that a credential was exposed and
   needs revocation or rotation. Treat it as compromised even if the output was later hidden. Never quote the
   value, a substring, hash, raw transcript, screenshot, or attachment that contains the value.
2. Immediately open an **Incidents** record in the affected project's Notion, with `Type = Security` and
   `Status = New`. Use the `Incidents` data-source ID in the project's `notion-itsm.md` (the database table) and verify
   the mapped source and its schema. Name the project before the write. If retrying a write or another skill
   already reported this exact exposure, check for the existing record and reuse it. Each distinct exposure
   needs its own incident. Apply the same procedure if the user reports a confirmed exposure.
3. In `Name` and `Description` record the credential kind, known affected project/environment/service,
   timestamp and timezone, where it appeared, and the audience or access scope if known. Use safe locators
   such as the variable name, repository-relative path and line, and chat or run ID when appropriate. Link
   restricted evidence only if doing so grants no additional access. State unknowns and list what is already
   contained, what still needs revocation or rotation, and the responsible owner if known. Set `Started at`
   and link affected services when known. Use the project's severity rules when there is sufficient evidence.
4. Verify the incident exists with `Type = Security`, then return its link and the urgent revocation or
   rotation status. Coordinate revocation or rotation with the credential owner under the project's normal
   authorization rules. Keep the record open until containment and rotation or revocation are verified.
5. If the project's map, `Incidents` source (full template), write permission, or Notion connection is
   missing, report that the incident could not be filed. Provide a sanitized draft and the specific missing
   prerequisite. Use `config.md` § Lookup for setup or repair. Never search by database name, write into the
   shared template, or report success without a verified record. Keep the user informed of the urgent
   revocation or rotation even while registration is blocked.

This file is shared across the plugins. Its source is `plugins/startup/secret-handling.md` in `startup-skills`.

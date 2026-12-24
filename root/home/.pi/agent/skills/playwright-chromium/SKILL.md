---
name: playwright-chromium
description: >
  Drive the signed-in automation chromium (ungoogled) through the
  Playwright MCP extension: live reads and edits on sites the operator
  is logged into -- LinkedIn profile edits and other signed-in web
  automations. Owns the connection notes, the act-verify-act
  discipline, and the write seatbelt. Site-specific field maps and
  content rules live in each topic's repo, not here. Triggers:
  browser automation, web automation, playwright, chromium,
  signed-in site edit, LinkedIn edit, live site write.
---

# Playwright in chromium: signed-in site automation

The browser is the operator's real chromium with real logged-in
sessions: every write is live, immediately. This skill owns HOW the
browser is driven safely. WHAT gets typed -- field maps, content,
facts -- belongs to the topic's repo; for example, the career
surfaces (LinkedIn, portfolio, profile README, resume) live in
~/Projects/career-presence/docs.

## Connection notes (this machine)

- The browser is ungoogled-chromium via the Playwright extension; the
  server entry in ~/.pi/agent/mcp.json uses
  `--cdp-endpoint=extension://chrome?executablePath=/home/nate/.local/bin/chromium`.
- The server is codemode-exposed (browser_* tools are NOT in the main
  prompt -- drive them from codemode scripts calling
  tools.mcp__playwright__browser_*). Multiple calls per script are fine
  -- but keep act -> verify -> act, and abort the script the moment a
  step surprises you. (Direct exposure is a one-line mcp.json change if
  the codemode hop ever proves too clumsy; the seatbelt below applies
  either way.)
- A new session shows the extension's connect page once: the operator
  picks the tab to drive (a named group, e.g. the cyan "linkedin" one).

## The seatbelt

- Read-only inspection (navigate, find, snapshot, evaluate) may run
  without asking. Writes (click, type, fill, select, submit) only
  after the operator's "go" on the exact text shown.
- Never click Save/Submit without first stating what the form contains.
- Do not batch actions: snapshot -> act -> snapshot -> confirm. One
  action per step, verified.
- Some sites' snapshots are enormous; prefer browser_find over
  re-snapshotting.
- Typed content comes from the topic's source of truth, never from
  memory or invention; if a needed fact is missing, ask the operator.
- Before any edit, confirm the signed-in session is the account you
  think it is (check the page URL).
- Agent-written text is pure ASCII (house rule). Preserve a site's or
  file's existing punctuation style -- edit around it, do not churn
  unrelated characters.

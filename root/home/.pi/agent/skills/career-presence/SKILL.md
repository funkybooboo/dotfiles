---
name: career-presence
description: >
  Edit and sync the operator's career surfaces from one source of
  truth: LinkedIn (nate-stott1), portfolio natestott.net, GitHub
  profile README (funkybooboo), Awesome-CV resume. Canonical facts and
  per-surface guides live in the PRIVATE career-presence repo
  (~/Projects/career-presence, docs/); this skill owns the safety
  rails and the live-browser (playwright) mechanics, not the content.
  Triggers: LinkedIn, resume, portfolio, cover letter, headline,
  blog post, recruiter, featured projects, job hunt, sync my sites.
---

# Career presence: safety rails + live-browser mechanics

The career-presence repo (~/Projects/career-presence, private, cloned
by dotfiles setup.sh) is the home of the topic:

- docs/facts.md -- canonical facts: identity, timeline, education,
  projects, allowed metrics, public-vs-private policy, carries-matrix.
- docs/{linkedin,website,github-profile,resume}.md -- per-surface
  guides: structure, deploy flows, traps.
- repos/ -- the surface repos as submodules; the working copies.

This skill owns HOW edits happen safely -- especially live LinkedIn
writes through the browser. Content questions answer to the repo.

## The surfaces and their edit paths

| Surface | Edit path |
|---|---|
| LinkedIn `in/nate-stott1` | Live browser (below); field map -> docs/linkedin.md |
| natestott.net | repos/funkybooboo.github.io; push main -> Actions Jekyll -> live in ~2 min |
| GitHub profile README | repos/funkybooboo README.md; push (instant) |
| resume | repos/resume resume.tex; `make xelatex`; commit tex+pdf together |

Every surface except LinkedIn is PUBLIC: a push IS publication.
LinkedIn is live on click.

## The prime rule: facts first

Canonical facts (titles, employers, dates, education, publications,
projects, metrics, contact) live ONLY in the repo's docs/facts.md.
Workflow for any content change:

1. Identify the underlying FACT that changed (title? project? metric?).
2. Update docs/facts.md (commit in the career-presence repo) -- it is
   the source of truth.
3. Read the carries-matrix in facts.md; enumerate every surface
   carrying that fact, and offer the operator the full propagation
   list.
4. Draft each surface's change; do not apply until the operator says go.

Never let two surfaces disagree on a fact. Wording may differ (each
surface has its purpose); facts may not.

## Safety rules

- Draft -> show the exact text -> wait for "go" -> apply. No exceptions,
  for any surface. A site push is live in ~2 minutes; a README push is
  instant; a LinkedIn click is live.
- Never invent, round, or promote a metric. Every number must already
  exist in docs/facts.md; if it is not there, ask the operator.
- Never invent an employer, title, or date. Ask when unsure.
- The featured-projects list and its order are facts, not per-surface
  choices.
- Cover letters are per-application artifacts: draft them in the
  career-presence repo or a scratch dir, never in the public resume
  repo.
- Agent-written text is pure ASCII (house rule). Preserve existing
  punctuation style (em dashes etc.) where a file already uses it -- edit
  around it, do not churn unrelated characters.

## Precedence

- Prose register, tone, and drafting discipline -> the communication
  skill owns it; this skill owns WHERE text goes and HOW safely.
- Code/build edits inside the surface repos -> craft.
- LinkedIn edit pages, field map, and surface traps -> the repo's
  docs/linkedin.md.
- What a fact IS -> the repo's docs/facts.md; when in doubt, ask the
  operator.

## Connection notes (playwright, this machine)

- The browser is ungoogled-chromium via the Playwright extension; the
  server entry in ~/.pi/agent/mcp.json uses
  `--cdp-endpoint=extension://chrome?executablePath=/home/nate/.local/bin/chromium`.
- The server is codemode-exposed (browser_* tools are NOT in the main
  prompt -- drive them from codemode scripts calling
  tools.mcp__playwright__browser_*). Multiple calls per script are fine
  -- but keep act -> verify -> act, and abort the script the moment a
  step surprises you. (Direct exposure is a one-line mcp.json change if
  the codemode hop ever proves too clumsy; the safety rules below apply
  either way.)
- Read-only inspection (navigate, find, snapshot, evaluate) may run
  without asking. Writes (click, type, fill, select, submit) only after
  the operator's "go" on the exact text shown.
- A new session shows the extension's connect page once: the operator
  picks the LinkedIn tab (cyan "linkedin" group).
- Do not batch browser actions: snapshot -> act -> snapshot -> confirm.
- LinkedIn snapshots are enormous; prefer browser_find over re-snapshot.

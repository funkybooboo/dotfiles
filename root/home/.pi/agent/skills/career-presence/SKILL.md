---
name: career-presence
description: >
  Edit and keep in sync the operator's five job-advertising surfaces: the
  LinkedIn profile (nate-stott1), the portfolio site natestott.net
  (funkybooboo.github.io), the GitHub profile README (funkybooboo), and the
  Awesome-CV resume repo. Facts-first: canonical titles, dates, projects,
  and metrics live in references/facts.md; a change updates the facts, then
  propagates to every surface that carries them. Triggers: linkedin, resume,
  portfolio, my website, blog post, cover letter, github profile, headline,
  about section, featured projects, experience section, job hunt, recruiter,
  sync my sites, career presence.
---

# Career presence: the five surfaces

## The surfaces and their jobs

| Surface | Its job (edit with this in mind) | Edit path |
|---|---|---|
| LinkedIn `in/nate-stott1` | Recruiter-search surface: headline feeds LinkedIn's search index, About is the recruiter narrative, Experience is read most closely | Live browser via the playwright MCP extension -> references/linkedin.md |
| natestott.net (repo `funkybooboo.github.io` at ~/Projects) | Portfolio: narrative About, skills, experience, projects, blog | Edit repo, push main -> GitHub Actions Jekyll build -> live in ~2 min -> references/website.md |
| GitHub profile README (repo `funkybooboo` at ~/Projects) | Engineer first-impression; mirrors the site About plus links | Edit README.md, push -> references/github-profile.md |
| resume repo (`~/Projects/resume`) | The PDF artifact attached to applications | Edit resume.tex, `make xelatex`, commit tex+pdf -> references/resume.md |

Every one of these is PUBLIC. Publishing is one push or one click away.

## The prime rule: facts first

Canonical facts (titles, employers, dates, education, publications,
projects, metrics, contact) live ONLY in `references/facts.md`. Workflow
for any content change:

1. Identify the underlying FACT that changed (title? project? metric?).
2. Update `references/facts.md` (and commit) -- it is the source of truth.
3. Read the carries-matrix in facts.md; enumerate every surface carrying
   that fact, and offer the operator the full propagation list.
4. Draft each surface's change; do not apply until the operator says go.

Never let two surfaces disagree on a fact. Wording may differ (each surface
has its purpose); facts may not.

## Safety rules

- Draft -> show the exact text -> wait for "go" -> apply. No exceptions,
  for any surface. A site push is live in ~2 minutes; a README push is
  instant; a LinkedIn click is live.
- Never invent, round, or promote a metric. Every number must already
  exist in references/facts.md; if it is not there, ask the operator.
- Never invent an employer, title, or date. Ask when unsure.
- The featured-projects list and its order are facts, not per-surface
  choices.
- Cover letters are per-application artifacts: draft them OUTSIDE the
  public resume repo, never commit them there.
- Agent-written text is pure ASCII (house rule). Preserve existing
  punctuation style (em dashes etc.) where a file already uses it -- edit
  around it, do not churn unrelated characters.

## Precedence

- Prose register, tone, and drafting discipline -> the communication skill
  owns it; this skill owns WHERE text goes and WHAT it must contain.
- Code/build edits inside the repos -> coding-rules.
- LinkedIn browser mechanics and the edit-form field map ->
  references/linkedin.md.
- What a fact IS -> references/facts.md; when in doubt, ask the operator.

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

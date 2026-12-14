# PR craft

Modes: Publish (PR titles and bodies, issues, changelogs) and the commit half
of Record. Read this before writing any text that describes a change to code
for another reader.

The description is the only place the *why* is ever written down. The diff
answers what changed, line by line. Everything the diff cannot say is your
job.

## Contents

- Title
- Body
- Commits
- Issues and bug reports
- Changelog and release notes
- Anti-patterns
- Checklist

## Title

One imperative sentence, standalone, 72 characters or fewer. Subsystem
prefix only if the repo already does that.

Test: `If applied, this will ___`. If it does not complete, rewrite.

| Weak | Better | Good |
|---|---|---|
| Fix bug | Fix overflow in profile modal | Clamp bio length to column limit in profile save |
| Webhook fixes | Retry failed webhooks | Return 503 on transient DB errors so Stripe retries |
| WIP | Add retry | Retry failed webhook deliveries with backoff |

If the title needs two clauses, it is probably two PRs.

## Body

Length scales with **risk**, not diff size. A dependency bump is one line.
Ten lines touching auth get the full shape.

```
## Why
<the problem, one or two sentences. Link the issue, don't only link it.>

## What changed
- <behavior change, 3-5 bullets, scope not file list>

## How I verified it
<exact commands run and what they printed; manual cases; before/after>

## Risk and rollout
<flag, migration, reversibility, what breaks if wrong. "Low: copy only" is fine.>

## Out of scope
<deliberately not done here, with a link if tracked>

## Docs
<doc updated, or "no docs describe this behavior">
```

Rules that keep it honest:

- **Write from the final diff, not the task.** The prompt said "add
  retries"; you also refactored error types and deleted a flaky test. The
  diff is the truth.
- **List every behavior change, including unrequested ones.** If a bullet
  starts with "also", decide whether it belongs in this PR.
- **Verification is what CI does not cover.** Not "tests pass".
- **Answer out-of-scope pre-emptively.** Saves a round trip and records
  that the omission was deliberate.
- **The docs line is a decision, not a checkbox.** A behavior change with
  an empty docs line makes docs wrong from merge onward.

## Commits

Subject: imperative, capitalized, 50 characters or fewer, no trailing
period. Body wrapped at 72, explaining what and why, not how. Blank line
between subject and body.

A one-line commit is correct when the change is self-evident. It is not
correct because you are in a hurry.

If a commit needs "and" in the subject, it is two commits.

## Issues and bug reports

Goal: let the maintainer reproduce it without asking you anything.

```
Title: <object> - <deviation>, e.g. "parse_config: 2.1 rejects trailing comma"

Environment: version, OS, runtime
Repro rate: 5/5
Steps from a known start state:
1. <one action per step, exact labels>
2. ...
Expected: <what you expected>
Actual: <what happened, verbatim, including numbers in errors>
Already tried: <and what each did>
```

- **Symptoms, not diagnosis.** State your theory separately and label it.
- **Search first and say so.** `Searched "trailing comma 2.1" -- only #402,
  which is the different case where ...`
- **Do not claim a bug you cannot demonstrate.** Assume your setup is wrong
  until shown otherwise; then maintainers owe you an apology instead of you
  owing them one.
- **Trim the transcript.** Relevant twenty lines, not the whole session.
- **Never a screenshot of text.** Paste it.

## Changelog and release notes

User-visible behavior, in the user's words. No internal names, no file
paths, no "refactored". One line per change. Migration steps called out
separately and explicitly.

## Anti-patterns

- Description that paraphrases the prompt
- "Also improved..." with no list
- Verification section that says "tests pass"
- Claimed behavior absent from the diff
- Every section filled generically
- Issue with a title like "doesn't work"

## Checklist

- Title completes `If applied, this will ___`
- Why is one or two sentences and links the issue
- Every behavior change listed, requested or not
- Verification names commands and output
- Risk, rollback, and out-of-scope stated
- Docs line answered

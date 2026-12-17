---
name: no-prose
description: >
  Audit agent-facing prose and replace enforceable rules with code,
  guards, scripts, and tests. Classifies each claim: restates code or an
  existing check (delete), mechanically enforceable (enforce, then
  delete the prose), or irreducible judgment (keep, one line). For
  AGENTS.md files, skill bodies, repo agent docs, and extension prompt
  strings. Records bytes before and after. Blinded ablation only when
  the operator explicitly requests it. Triggers: run no-prose, audit
  AGENTS.md, prune agent instructions, prose accretion, context diet,
  tighten instructions.
disable-model-invocation: true
---

# No prose

Audit unstructured agent-facing text in scope -- the files the operator
names, else the cwd's AGENTS.md and repo agent docs. Record byte counts
before and after.

## Classify each claim, not each file

- **Restates code, types, or an existing check.** Delete. The enforcer
  already carries it; prose beside a check goes stale and misleads.
- **Mechanically enforceable.** Convert to the least skippable
  mechanism (the ordering lives in the template repo's fix doc,
  docs/dev/workflows/fix.md), prove the check fires on
  a real violation, then delete the replaced prose. Never leave
  prose beside its replacement.
- **Irreducible judgment.** Keep it, in one line, with the reason it
  cannot be enforced.

Never delete an operational, runtime, or security rule based on a
speculative sketch for enforcing code you did not write and verify.

## Shrink the always-on surface first

Root instruction files and skill descriptions are paid every turn.
Move task-specific judgment into reference files loaded on named
conditions. Keep the always-on file to judgment calls plus one-line
rule-to-enforcer pointers. Descriptions under 1024 characters, third
person, what and when.

## Ablation -- only on explicit request

Pre-register the prune rule before running anything. Three conditions
across fresh sessions on clean checkouts differing only in the text:
full instructions, domain-only, minimal root. Grade blinded diffs and
built artifacts, not self-reports. Delete what fails the pre-registered
rule; convert recurring failures into checks, never new prose.

## Report

Files and bytes before and after; each surviving claim's reason; every
conversion with its proof. No padding.

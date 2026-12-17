---
name: correct
description: >
  The defect loop: fix classes, not instances. Use whenever the operator
  corrects the agent's work or a defect appears (bug, failed check,
  review finding, incident, recurrence). Fix the class at the least
  skippable mechanism that works -- impossible to express, can't be
  written, fires without being asked, fails a rerunnable command, can't
  be bypassed locally; prose last. Prove each new check fires on the
  real historical defect. Record rule, enforcer, and proof commit in the
  repo's ledger. Full history sweep only when the operator asks or the
  reflex cannot classify. Triggers: operator correction, bug found,
  incident, failed check, review finding, recurring mistake,
  postmortem, why does this keep happening, root cause, rule ledger,
  sweep the history.
---

# Correct

Every defect is a class with a recurrence count, not an event. A class
counts at two occurrences; one is an anecdote. Fix the class at the
least skippable mechanism that works, prove the check fires on the real
historical defect, and record it in the repo's ledger.

## Mechanisms, ordered by skippability

Escalate each class to the strongest mechanism that works. The list is
illustrative, not exhaustive -- anything that makes the class harder to
repeat counts, wherever it fits on this axis:

1. **Impossible to express.** One owner per state, one supported path
   per task, wrong import doesn't compile, dead code deleted. The
   structure teaches; an agent copying the nearest example copies the
   right thing. Fixes here are moves, renames, deletions -- never new
   prose.
2. **Can't be written.** Types, invariants, schemas parsed at the
   boundary, exhaustive matching, illegal states unrepresentable.
   (rules 1-5 in `craft/references/rules.md`; read
   `craft/references/<lang>.md` for the
   language's enforcement or substitute.)
3. **Fires without being asked.** Static analysis, dynamic analysis,
   lint whose error names the replacement, runtime checks, assertions,
   invariant guards in production.
4. **Fails a rerunnable command.** Tests, property tests, fuzzing,
   benchmarks, formal specs, model checking. (Apply
   `craft/references/testing.md`.)
5. **Can't be bypassed locally.** CI, pre-commit, cron -- running the
   same command you ran locally.
6. **Nothing fails when skipped.** Prose, comments, docs. Judgment
   calls only, and always last.

Drop a mechanism only when it is shown to fail. A rule that was already
documented and recurred proves the doc failed: escalate in the same
change.

## The loop

1. **Reflex (default).** The operator corrects the work, or a defect
   surfaces. Fix the class, not the instance -- every place with the
   same fault. Pick the least skippable mechanism that works. Prove it:
   run the new check against the real historical defect and watch it
   fire; a check nobody watched fire is a guess. Record the ledger row.
2. **Sweep (on request, or when the reflex cannot classify).** Run the
   repo's `tools/mine.sh` (every repo created from the template --
   ~/Projects/template -- already carries it; a repo without it gets
   `tools/` copied in from the template, following that repo's script
   conventions), group the output into classes at two-plus
   occurrences, then run the reflex per class.

Report: each class with its evidence, the mechanism chosen, why
every less skippable one didn't work, and the user-visible behavior
the class breaks.

## The ledger

Each repo keeps this table in `ledger.md` at the repo root, managed by
`tools/ledger.sh` (`add`, `list`, `check`; carried by the template):

| rule | enforcer | proof |
|---|---|---|
| example: no raw SQL string concatenation | parameterized-query lint | abc1234 |

`check` fails on a rule without an enforcer, an enforcer without a proof
commit, or an expired exemption -- wire it into the repo's CI so the
same command runs locally and in CI. A rule with no enforcer and no
expiry is a bug in the ledger.

Exemptions go in the enforcer cell with three things: the reason, an
expiry date, and the operator's approval. Unexpired-but-unused
exemptions get deleted.

When the harness itself is the target (dotfiles, skills, extensions),
the same rules apply: a correction becomes a guard, a script, or a
structure change before it becomes prose.

## Validation loop

After each fix, run the repo's checks and fix failures before moving
on. Do not advance on a red unit. Do not report success from a check
you did not watch pass.

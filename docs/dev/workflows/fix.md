# Fix

For anyone whose work just went wrong. Human or agent.
When you would read this: a bug appeared, a check failed, a migrate
run broke something, the operator corrected the work, or the same
mistake is happening again.

## The reflex

Every defect is a **class**, not an event. Fix the class, and the
instance dies with it; fix only the instance, and the class comes
back. A class counts at two occurrences -- one is an anecdote, two is
a pattern.

1. **Fix the class, not the instance.** Find every place with the
   same fault. To hunt classes you have not noticed yet, read the
   migration-writing rules (each one is a scar with its worked
   example, [migrations.md's rules
   section](../../operator/migrations.md)) and run
   `tools/mine.sh` -- the correction-commit enumerator, built for
   exactly this hunt.
2. **Escalate to the least skippable mechanism that works.** A rule
   that was already documented and recurred proves the doc failed:
   escalate in the same change.

   Ordered from hardest to skip to easiest:

   1. **Impossible to express** -- the migration's structure, the
      symlink layout; copying the nearest example copies the right
      thing
   2. **Can't be written** -- the gate parses it before the machine
      ever sees it (bash -n, json, systemd-analyze)
   3. **Fires without being asked** -- the lint gate's scans (the
      grep-c trap, ASCII, docs drift and truth)
   4. **Fails a rerunnable command** -- a standalone migration test
      run, the self-test
   5. **Can't be bypassed locally** -- the hooks and CI running the
      same commands you ran
   6. **Nothing fails when skipped** -- prose, docs, comments.
      Judgment calls only, and always last.

   Drop a mechanism only when it is shown to fail.
3. **Prove it fires.** Run the new check against the real historical
   defect and watch it fail. A check nobody watched fire is a guess.
4. **Record the row.** `tools/rulebook.sh add "rule" "enforcer
   "proof sha"` -- the rule, the mechanism that now enforces it, the
   commit where it was proven. The contract and the table live in
   [RULEBOOK.md](../../../RULEBOOK.md).
5. **Record the trap.** If the defect has a condition and a tool --
   a grep that exits 1 on its own success, a wait with no failure
   detector, a glob that expands in the wrong shell -- it belongs in
   the migration-writing rules, each with its worked example. A trap
   without its fix recorded comes back at the worst hour.

## Exemptions

A rule that must be temporarily broken carries an exemption in the
rulebook's enforcer cell: the reason, an expiry date, and the
approval -- `exempt until 2027-06-01 (reason: ...;
operator-approved)`. `tools/rulebook.sh check` fails on expired
exemptions, so an exemption is a countdown, not a pardon.
`--no-verify` on a hook is an exemption that must be recorded, not a
convenience.

## After the fix

Run `tools/lint.sh` and fix every failure before moving on. Do not
advance on a red check.
Do not report success from a check you did not watch pass.

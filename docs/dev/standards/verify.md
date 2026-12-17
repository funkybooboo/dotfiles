# Verify

For anyone claiming something works. Human or agent.
When you would read this: before you say "done", and before you trust
a claim someone else made.

This repo has no unit test suite. Its proof floor is four checks, and
a claim of done names which one it rode:

1. **The lint gate** (`tools/lint.sh`): the repo is internally
   consistent -- everything parses, the docs agree with the
   migration tree, every rule has its enforcer and proof. It proves
   nothing about the machine.
2. **The guards' self-test** (`tools/selftest.sh`): every check fires
   on a real violation and the full gate passes clean. It proves the
   guards are worth trusting, not that the work is right.
3. **The standalone migration test**: a migration runs alone, from
   its own shell, and does what its header says. Idempotent means
   the second run is a no-op, watched.
4. **The live drill**: the acceptance criterion's scenario, run for
   real on debbie, watched. A restore works when the file came back;
   a hook works when the bad commit was rejected; a guard works when
   the self-test fired it.

## The rules

- **"Verified" means you ran it and watched it pass.** "Should work"
  means you did not. Say which.
- **Every acceptance criterion maps to at least one drill.** A
  criterion no check can observe is not a criterion; rewrite it until
  it is.
- **Prove the failure mode too, when the guard is the point.** A
  check nobody watched fire on a real defect is a guess -- the
  rulebook's proof column exists for this.
- **Do not advance on a red check.** A red lint, a failed drill: the
  next move is the fix, not the next story.
- **Privileged verification is the operator's.** An agent hands over
  the exact command and reads the pasted output; it does not run it.

## What this replaces

The template ships a testing standard for code projects; this repo's
tests are structural (lint), reflexive (self-test), and behavioral
(drills).
The principle carried over unchanged: tests are the first proof that
something works, and done is checkable, not a feeling.

# Tooling

For anyone about to run, add to, or wonder about the repo's tools and
guards. Human or agent.
When you would read this: before calling a tool, before adding a
check, or when something just fired and you want to know what.

## The guards, and when they run

| Guard | Runs when | What it checks |
|---|---|---|
| `.githooks/pre-commit` | every commit | the secret scan on staged changes, then the full lint gate |
| `.githooks/commit-msg` | every commit | the message, via `tools/commitlint.sh` |
| `tools/lint.sh` | pre-commit, and CI on every push | shell syntax, JSON, ASCII, systemd units, the grep-c trap, docs drift and truth, the rulebook |
| `tools/selftest.sh` | before landing a guard change, and CI on every push | fires every guard on a real violation, then passes clean |
| `tools/rulebook.sh check` | inside the lint gate | every enforced rule has an enforcer and a live proof; the table is never empty |

Hooks are wired by migration 000617 (`git config core.hooksPath
.githooks`); a fresh clone gets the same discipline on its first
migrate run. `--no-verify` is an escape hatch whose use is recorded
in the rulebook, not a convenience.

## The toolbelt

Every tool is a script in `tools/`, in the language that suits it
(bash, so far). Each one's header comment says what it does, why it
exists, and how to call it. Run them from anywhere; they find the
repo root themselves.

| Tool | What it does |
|---|---|
| `tools/commitlint.sh` | validates commit messages: the header opens with the story or its topic, and every commit carries its `Story: DEB-nn` footer |
| `tools/rulebook.sh` | `add` a rule row, `list` them, `check` them; check fails on an empty table, an incomplete row, or an expired exemption |
| `tools/lint.sh` | the lint gate -- the local mirror of what CI checks |
| `tools/selftest.sh` | fires every guard on a staged real violation, then runs the gate clean; the proofs behind the rulebook, rerunnable |
| `tools/mine.sh` | enumerates correction-shaped commits (fix/bug/revert/...) for the defect-class hunt |
| `tools/lib.sh` | shared helpers; sourced by the others, never executed |

## How to add a check

When a defect teaches a rule (the method:
[workflows/fix.md](../workflows/fix.md)):

1. Add the check to `tools/lint.sh` (or as a structural change, a
   hook, a parse gate -- the least skippable mechanism that works).
2. Prove it fires on the real historical defect.
3. Add the rulebook row: `tools/rulebook.sh add "rule" "enforcer"
   "proof sha"`.
4. Add the violation to `tools/selftest.sh` so the proof is
   rerunnable forever.
5. CI runs the gate, so nothing else needs wiring.

## The self-test

Every guard's proof is one command: `tools/selftest.sh` stages real
violations, watches each check fire and name its violation, cleans
up, and passes the full gate. Run it after changing any guard; CI
runs it on every push. A check that stops firing is caught by the
self-test, not by the next real defect.

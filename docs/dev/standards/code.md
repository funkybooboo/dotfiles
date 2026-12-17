# Code Standards

For anyone writing or reviewing this repo's code: migrations, tools,
and the tracked configs under `root/`. Human or agent.
When you would read this: you are about to write a migration or a
script, or you are reading one and something feels off.

## Migrations

The writing standard -- idempotency, standalone testability, the
liveness rule, the summary-completeness rule, the grep-c trap, each
with its worked example -- has one home: [the writing section of
migrations.md](../../operator/migrations.md). Link there; do not
restate. What that home carries, in one line each:

- **One migration per concern**, numbered `NNNNNN-name.sh`, ordered
  by its number, idempotent on re-run.
- **Standalone-testable**: guard-source `_common.sh` first thing; a
  migration that cannot run alone is broken.
- **Waits report liveness**: heartbeat, dead-air bail, a cap -- a
  silent wait reads as a hang (the mason lesson, 000240).
- **A tool's stderr is part of its truth**: warnings reach the run
  summary, failures carry their cause.
- **Counts in error-exit contexts carry `|| true`**: grep exits 1 on
  zero matches, and the all-clean case becomes the crash case
  (000613).

## Tools and scripts

- **Header comment: what, why, how to call.** The operator reads the
  header at 2 a.m., not the body.
- **Set -u (and -e or an explicit failure counter); nothing dies
  silently.** Check what you use; name the failing step on the way
  out.
- **No privileged commands in anything an agent may run.** Anything
  needing root is handed to the operator as the exact command.
- **Source `tools/lib.sh`** for the shared helpers and the locked
  runtime; never execute it directly.

## Tracked configs

- **`root/home/` is symlinked, `root/etc/` and `root/usr/` are
  copied** -- the layout owns which; a new config file goes where its
  siblings live, and a migration links or deploys it.
- **Adopt-before-link for versioned state**: a file a program
  rewrites (a lockfile, a generated state) is committed once, then
  linked, so a rewrite lands in the repo where `git diff` can see it
  -- never the reverse (the herdr lesson).
- **Vendored content is named as vendored**, in its header or its
  allowlist comment: non-ASCII by design, operator-authored by
  design.

## Naming and comments

Names say what the thing is for: `rulebook.sh`, `selftest.sh`, the
story's id in every file that serves it.
Comment why, not what: the non-obvious reason, the external
workaround, the invisible rule. What the code already says needs no
comment.

## Enforcement

Every enforced code rule in this repo is a row in
[RULEBOOK.md](../../../RULEBOOK.md); if a standard has no enforcer,
fixing that is the first fix.
The method: [workflows/fix.md](../workflows/fix.md).

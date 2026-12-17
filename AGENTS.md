# AGENTS.md

The manual for AI assistants working in this repo. A router: the
rules live in the files it points at, not here.
Humans: [README.md](README.md) is the front door,
[docs/README.md](docs/README.md) the doc map.

## How this repo is worked

- Debbie (the Arch + Hyprland workstation) is managed declaratively
  from here: the repo is the source of truth, the machine converges
  to it. A fix applied only to the live system is a bug -- the next
  machine would not get it. The one standing exception is the
  symlinked `root/home/` tree: there a live edit is a repo edit, by
  design, and `git status` reports real drift.
- The operator owns the privileged and physical steps. Agents never
  run anything as root -- the exact command is handed over instead.
  The migration engine itself is the operator's to run: this
  machine's permission layer denies it outright, by design.
- Work serves one role: debbie and her operator. A piece of work
  that cannot say what it improves is an open question
  ([plans/open-questions.md](plans/open-questions.md)), not a story.
- Every commit: the header opens with the story or the topic it
  serves, and the footer cites the story (`Story: DEB-nn`). The
  hooks enforce it; the guards (secret scan, lint gate, self-test)
  run on every commit and CI runs them again on every push.
- Secrets never land in git: the Proton Pass vault holds them,
  `secretmgr` materializes them
  ([docs/operator/secrets.md](docs/operator/secrets.md)).

## Process

- Read [plans/roadmap.md](plans/roadmap.md) first; the list is the
  plan. Stories carry the work in [plans/stories/](plans/stories/);
  the proposal workflow is
  [docs/dev/workflows/plan.md](docs/dev/workflows/plan.md).
- The loop, start to ship: [plan](docs/dev/workflows/plan.md) ->
  [build](docs/dev/workflows/build.md) ->
  [ship](docs/dev/workflows/ship.md), with
  [operate](docs/dev/workflows/operate.md) running what shipped and
  [fix](docs/dev/workflows/fix.md) invoked from wherever something
  went wrong; the [overview](docs/dev/workflows/README.md) carries
  the shape.
- Every enforced rule pairs with its enforcer and proof in
  [RULEBOOK.md](RULEBOOK.md). Nothing is "done" that a check did not
  watch pass ([verify](docs/dev/standards/verify.md)).
- Writing any file: [docs/dev/standards/writing.md](docs/dev/standards/writing.md).
- When a story ships: flip its status, its dated record lands in
  [plans/history/](plans/history/README.md). A dead idea is removed
  completely.

## Commands

```
devenv shell              # one-time: build the locked guard runtime + wire the hooks
devenv tasks run guard:lint          # the full lint gate
devenv tasks run guard:rulebook-check
devenv tasks run guard:selftest      # every guard fired on a real violation, then clean
tools/rulebook.sh add "rule" "enforcer "proof sha"
./migrate.sh              # the operator's to run, not the agent's
```

The guards and how they are wired:
[docs/dev/guides/tooling.md](docs/dev/guides/tooling.md).

## Writing a migration

The standard -- idempotency, standalone testability, guard-source
`_common.sh`, liveness on waits, warnings that reach the summary --
lives in one place:
[docs/operator/migrations.md](docs/operator/migrations.md#writing-a-migration).
A migration that cannot run standalone is broken; a wait without a
failure detector reads as a hang; a count in an error-exit context
carries `|| true` (grep exits 1 on zero matches).

## Where things live

| Path | Contents |
|------|----------|
| [migrations/](migrations/) | one idempotent script per concern, `NNNNNN-name.sh` in order |
| [root/](root/) | the deployed tree: `home/` symlinked into `~/`, `etc/` and `usr/` copied |
| [tools/](tools/) | the toolbelt; [tools/lib.sh](tools/lib.sh) is the shared helper |
| [docs/](docs/) | docs by reader, indexed in [docs/README.md](docs/README.md) |
| [plans/](plans/) | roadmap, stories, specs, ADRs, dated history, open questions |
| [RULEBOOK.md](RULEBOOK.md) | every enforced rule, its enforcer, its proof |
| [sources/](sources/) | git submodules, consumed in place or built from source |

## Session traps

- The migration engine's name is denied to agents on this machine --
  hand the operator the exact command. Editing a migration file is
  fine; running the engine is not.
- New `.md` files need the operator to name them in-session (the
  markdown guard); non-ASCII in agent-written content is blocked
  outright -- vendored content that needs it carries a path
  exemption in `tools/lint.sh`.
- The nix substitution caps (`http-connections 2`, the IPv4
  preference) are honest posture against a proven-broken tunnel
  path, not superstition -- the warning carries its cause until the
  router-side fix lands (the homelab's OPS-72 window).
- `docs/keybindings.md` is generated on the machine and deliberately
  not tracked; do not link it or commit it.

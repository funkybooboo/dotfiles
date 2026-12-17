# Build

For anyone turning a story into a change. Human or agent.
When you would read this: a story sits at the top of the roadmap and
you are about to write a migration or edit a tracked config.

## The loop

1. **Change the repo, not the machine.** This repo is the declaration;
   the machine converges to it. A fix applied only to the live system
   is a bug -- the next machine would not get it, and the next
   migrate run might stomp it. If you must touch the live tree to
   diagnose, bring the finding back into the repo before moving on.
   The one standing exception is the symlinked live tree itself:
   `root/home/` is linked into `~/`, so editing a live file edits the
   repo and `git status` reports real drift -- that is the design.
2. **One migration per concern, or a config edit.** New runtime steps
   become a migration in `migrations/` (the writing standard, with its
   worked rules, is [migrations.md's writing
   section](../../operator/migrations.md)); tracked config that a
   migration already links needs no new migration. Small, complete
   changes, committed as you go.
3. **Lint before anything live.** `tools/lint.sh` is green before the
   change lands; the hooks run it for you on every commit anyway.
4. **Commit small and often.** Each commit is one complete logical
   change; its header opens with the story or the topic it serves,
   and its footer cites the story (`Story: DEB-nn`) --
   [commitlint](../guides/tooling.md) rejects anything else.
5. **Prove it before you call it done.** A migration is
   standalone-testable by design (guard-source `_common.sh`, no
   privileged commands inside); a config change is proven by the
   drill its story names. The proof floor is
   [verify.md](../standards/verify.md).
6. **Update the docs in the same change.** A change that changes
   behavior updates the doc that describes the behavior -- same
   commit. The docs standard:
   [documentation.md](../standards/documentation.md).

## The guards are the judge

The hooks fire on every commit (secret scan, the lint gate, the
message form); CI runs the same gate plus the rulebook and the
self-test on every push.
Green means landable; red means work stops until it is fixed.
A red gate is never an inconvenience to route around -- it is the
system doing its job, and `--no-verify` is a recorded exemption, not
a convenience.

## Dependencies and updates

- Advisories are triaged the moment they are seen -- they never wait
  for a migrate run to be looked at.
- Pins roll deliberately (`flake.lock` rides the 000600 roll-forward;
  submodule pointers roll on `setup.sh`; language runtimes ride mise)
  and never ahead of compatibility: a pin that outruns what it
  supports is a defect, not freshness (the erlang-ls build is the
  standing example -- mason's pinned toolchain predates OTP 29's
  deprecations, so the build rides the flake-pinned beam27 rebar3,
  000615).
- Every roll is a small, story-cited commit, and the gate runs on it.

## Review

The checklist, for the reviewer (even when the reviewer is you,
later):

- Every acceptance criterion is met and visible in the diff
- The migration is idempotent and standalone-testable; its waits
  report liveness; its warnings reach the summary
- Names say what they mean; no comment explains what code should say
- Errors are handled, not swallowed
- Docs updated with the change; no dead links
- Nothing snuck in that the story does not cover -- that is a new
  story

When the criteria pass, read [ship.md](./ship.md).

# DEB-16: pi harness rides out dry meter pools

As the operator, I want my pi sessions and their child agents to
ride out dry LLM meter pools on their own -- the session model
spilling to the tier that still serves, child launches rerouted
before they burn a hard 429, and compaction that continues the
task instead of halting it -- so a dry pool never kills a working
session again.

**Status**: shipped and verified live (2026-12-29 night). The
build nights of DEB-9 exposed all three failure modes: a hard 429
off a dry Ollama pool (meter at $0 of $300) killed session
starts; the OpenCode Go pool reported "rate-limited" at 100% used
while still serving every request; and `compact_session` ended
its run with the session idle until the operator nudged it. All
fixes live in the dotfiles extensions (root/home/.pi/agent/
extensions/), symlinked into the live tree; pi itself stays
upstream.

Two pool facts carry the design. First, "rate-limited" on the Go
meter is SOFT -- observed serving at 100% used -- while a dry
Ollama pool is a hard 429, so a session with a Go key available
is strictly better off on the soft tier; the spill is gated on
key existence, never meter status. Second, the reroute policy is
pure logic (extensions/lib/pool-tier.mjs) tested with
`node --test` without a pi session; only the money-guard and
compact extensions hold the pi-facing halves.

## Acceptance criteria

- [x] Given the Go key exists, when a session starts or a probe
      runs while the Ollama pool is dry, then the session model
      spills to opencode-go/glm-5.3 -- gated on key existence,
      not meter status, so "rate-limited" (soft, serving at 100%
      used) never blocks the spill. Verified live: this session
      and the headless probe both ran opencode-go/glm-5.3.
- [x] Given a hard 429 off the Ollama pool, when the Go key is
      missing too, then the guard reports the dry state instead
      of spilling -- key existence is the gate, no magic.
- [x] Given a dry Ollama pool, when a subagent or subagent_launch
      tool call fires, then child launches targeting ollama-cloud
      are rerouted at tool_call time to the Go tier (input
      mutated in place, a notify marks every reroute). Verified
      live: a headless scout child's session record shows
      opencode-go/glm-5.3:low where the dry default would have
      burned the 429.
- [x] Given the batch form of a launch (tasks[] with no
      top-level model), when the guard counts launches, then the
      absent top-level model is not counted -- the tasks are the
      launches; the default is never double-booked.
- [x] Given an explicit model choice or `"inherit"`, when the
      guard evaluates it, then only ollama-cloud targets reroute;
      `"inherit"` never reroutes (the parent model is alive by
      definition).
- [x] Given the reroute policy, when pool-tier.mjs or its test
      changes, then `node --test pool-tier.test.mjs` (15 tests)
      runs green in the lib directory without a pi session.
- [x] Given `compact_session` is called mid-task, when the
      compaction completes, then the continuation message lands
      in the same second as the compaction entry and the agent
      resumes on its own. Verified live: session record shows
      compaction and the extension-sent continuation at 05:54:52,
      the agent resuming five seconds later with no nudge. (The
      old halt's root cause: a `followUp`-queued message drains
      only at a run's end, but `ctx.compact()` aborts the run, so
      the queue never drains; the fix branches on `ctx.isIdle()`
      and sends plain, which triggers the new turn immediately.)
- [x] Given a cancelled compaction, when onError fires with
      cancel/abort semantics, then nothing is queued -- the
      operator said stop. Given a failed compaction (any other
      error), then the task continues on the full context still
      in place.

Out of scope: the pi-core 1.11.0 abort-path bug seen in headless
runs ("Extension error (<boundary>): turn_end could not resolve
the persisted assistant entry ID" -- no user extension hooks
turn_end; it is upstream's to fix), meter resets, and any runtime
write to settings.json -- it is dotfiles-tracked and stays
untouched by the guards.

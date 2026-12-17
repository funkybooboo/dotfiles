# DEB-2: the maintenance tooling hardened end to end

As the operator, I want every maintenance run to be honest -- waits that report liveness, warnings that reach the summary, failures that carry their cause -- so that a healthy state is visible at a glance and nothing hides in scrollback.

**Status**: done (found and fixed 2026-12-15 through 2026-12-16, alongside DEB-1)

## What shipped

- **The liveness rule (rule 8)** -- the mason migration's thirty-minute silent wait with no failure detector read as a hang and cost two interrupted migrate runs; it now prints a heartbeat, bails on dead air, caps the total, and streams its output. The rule carries the worked example so no future wait is blind.
- **The summary-completeness class** -- 000600 discarded the nix step's stderr and never recorded its warning; the audit found the class (warn-without-record) and every offender was fixed. The warning now carries its cause every run. The rulebook gained the principle: a tool's stderr is part of its truth.
- **The grep-empty trap (rule 9)** -- the sbctl migration's all-signed check crashed on its own success (`grep -c` exits 1 on zero matches); counts in error-exit contexts carry `|| true` now, and pipelines are judged by the command that matters, not the tail.
- **The nix substitution verdict** -- five layers eliminated by experiment (firewall, IPv6, the daemon, every documented knob) before the parallel-curl reproduction pinned it: the tunnel path kills concurrent flows. The local posture is honest (the warning carries its cause; affected packages stay pinned) and the fix is filed where it lives: the homelab repo's OPS-72, riding the OPS-36 router window.
- **erlang-ls built on the OTP it was made for** -- mason's pinned 1.1.0 predates OTP 29's hard deprecations, proven by reproducing the recipe outside nvim; the build rides the flake-pinned beam27 rebar3, placed in mason's own layout so the retries stop, and the escript runs on the system OTP 29 via BEAM forward-compat.
- **nvim as a fully updating system** -- the four-layer model completed: the binary rides pacman, the config rides git, and the two internal layers now roll forward on every migrate run (`+Lazy! sync` headless; the mason registry via the synchronous refresh API -- the :MasonUpdate command cannot exist headless because mason lazy-loads). The lazy lockfile and extras state are now versioned (adopt-before-link, so a rewritten lock can never silently revert), the lockfile diff is the changelog, and the news-muter spec is deleted so updates announce their own breaking changes.
- **The dashboards' own debugging** -- `sec --deep`'s three parse bugs (auditctl's key format, the rule-load record pairs, the tab-indented summary lines) each found on the operator's live output and fixed with sample-verified tests before commit.

## Acceptance criteria

- [x] No migration waits blind; the rulebook carries the liveness rule
- [x] No warn-without-record anywhere in the tree; the audit swept it
- [x] The nix warning carries its cause; the root cause is filed in the homelab's OPS-72
- [x] erlang-ls installs, runs, and stops the editor and migrate errors
- [x] A migrate run updates plugins and the mason registry, and the lockfile diff is committable state
- [x] The next editor session's news alert carries the breaking-change notes
- [x] Every rule learned tonight lives in docs/operator/migrations.md as a named rule with its worked example

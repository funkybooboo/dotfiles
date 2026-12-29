# Rulebook

The registry of enforced rules: each recurring rule this repo holds,
paired with what enforces it now and the commit that proves the
enforcer fires on a real defect.

The contract:

- A rule with no enforcer is a bug in this file.
- An enforcer never watched fire on a real defect is a guess.
- A check that finds nothing fails: an empty table is a red, not a
  green.

Managed by `tools/rulebook.sh` (`add`, `list`, `check`); checked by
`tools/lint.sh` on every commit and by CI on every push. Exemptions
live in the enforcer cell and carry three things: the reason, an
expiry date, and the approval -- `exempt until 2027-06-01 (reason:
...; operator-approved)`.

The table moved here from the bottom of docs/migrations.md by DEB-4
(the template adoption): a repo's enforced rules are the first thing
a reader looks for, and the root is where they look. When a defect
appears: fix the class, not the instance; escalate the enforcer to
the least skippable mechanism that works; prove it fires on the
real defect; add the row. The full method lives in
[docs/dev/workflows/fix.md](docs/dev/workflows/fix.md).

| rule | enforcer | proof |
|---|---|---|
| every commit cites its story: a Story: DEB-nn footer | tools/commitlint.sh via .githooks/commit-msg | 3de6388 (the rule since 000617, watched live since; commitlint carries it from DEB-4) |
| the commit header opens with the story or the topic it serves: DEB-nn or a lowercase topic, then a colon | tools/commitlint.sh via .githooks/commit-msg | 58735b6 (new teeth; its own header passed through it, and the self-test fires each bad shape) |
| no secrets in commits: token patterns, private-key files, and secret configs without their .tmpl form are rejected staged | .githooks/pre-commit | 58735b6 (probed live 2026-12-17: a staged fake key rejected at exit 1) |
| every shell file parses before it can land (migrations, tools, hooks) | tools/lint.sh (bash -n) | 487f0d6 |
| every tracked JSON file is valid | tools/lint.sh | 8729d59 |
| agent-written content is ASCII only (vendored math symbols and operator-authored glyphs allowlisted by path; accented Latin letters always kept as-is, and .po/.pot catalogs may carry typographic punctuation, per the live ascii-guard hook) | tools/lint.sh + root/home/.pi/agent/extensions/ascii-guard.ts (live sessions) | 77c4e43 (lint leg); 739a649 (exemption boundaries probed live, 14 cases) |
| tracked units are systemd-analyze clean before deploy (the misplaced OnFailure that killed the alert leg) | tools/lint.sh | 6fe5df1; b02b794 (the check reborn: the self-test fires a staged misplaced key on every push -- the old pipe-to-if under pipefail swallowed every verify that flagged anything, born-red CI green 2026-12-24); ee8b538 (scoped to the unit under test: the runner's own closure warnings stay out) |
| grep -c counts in error-exit contexts carry or-true (grep exits 1 on zero matches -- 000613 crashed on its own success) | tools/lint.sh (grep-c trap scan) | 673ef1e |
| the docs agree with the migration tree: stated count matches disk, relative links resolve, migration numbers are unique | tools/lint.sh (docs-drift checks) | 6a001c0 |
| every migration the docs reference exists (no phantoms), and every migration in the tree is documented | tools/lint.sh (docs-truth checks) | 6a001c0 |
| a check that finds nothing fails, never passes -- the vacuous ledger pass ran for days | tools/rulebook.sh check (empty-table guard) | 3460a78 |
| the runtime is locked: every tool the guards invoke comes from devenv.nix, never the machine | tools/lib.sh re-exec under the pinned bash + CI on the locked runtime | 70ef013 (the profile builds from cache and the guard tasks run green through it) |
| every guard's proof is rerunnable from one command | tools/selftest.sh via the guard tasks + CI | 58735b6 (20 checks, all green, no trace left) |
| link helpers never link a path onto itself: a dest that resolves back to the source (a hand dir-symlink inside a link_tree'd tree) is skipped, not backed up and self-linked | migrations/_common.sh _dest_is_src guard in _resolve_conflict + link_dir, fired by tools/selftest.sh section 4 (the staged 2026-12-29 extensions/lib shape) | 2294d44 |

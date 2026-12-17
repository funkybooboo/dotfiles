# DEB-4: the template adoption -- the house shape lands

As the operator, I want this repo to carry the working system the
template repo seeds -- guards that fire and prove themselves,
workflows and standards with a home, the rulebook at the root, and
the planning layer the homelab already runs -- so that the repo's
conventions are enforced by the repo instead of remembered by the
agent.

**Status**: done (shipped 2026-12-17 through five commits; the
record is
[history/2026-12-17-DEB-4.md](../history/2026-12-17-DEB-4.md))

## Provenance

Ported from the template repo (`~/Projects/template`, tag v2.1.1; its
ADOPTION.md is the map, the homelab's OPS-74 through OPS-78 the
worked example). The template's own adoption rule governs: this
repo's lived experience wins where the two disagree; every guard
gets wired, proven firing, and recorded.

## The decisions

- **commitlint adapted to the house forms**: the header opens with
  the story or the topic it serves (new teeth -- the house form
  recent headers already carry), and the lived `Story: DEB-nn`
  footer rule stays. The homelab chose header-based citation; this
  repo's footer rule predates the template and is not rewritten
  under it.
- **The rule table moves to RULEBOOK.md at the root**;
  `tools/rulebook.sh` replaces `ledger.sh` (dead ideas go
  completely, the vacuous-pass scar carried into the port's
  header).
- **Docs take role homes**: `operator/` (the machine docs, moved
  from the docs root) and `dev/` (workflows, standards, guides).
- **The runtime locks**: devenv.nix pins every tool the guards
  invoke, with the guard tasks as its front door, and CI runs the
  same commands on the locked runtime.
- **The guards' self-test** (the v2.1 headline): every check fires
  on a staged real violation, then the unmodified gate passes
  clean.

## Not ported, with reasons

- **gitleaks**: the repo's own staged secret scan (token patterns
  plus the `.tmpl` and key-file rules) is a working equivalent with
  dotfiles-specific teeth a generic scanner does not carry; adopting
  both would duplicate the secret gate.
- **CHANGELOG.md**: [plans/history/](../history/) owns the shipped
  narrative -- one home per truth.
- **CONTRIBUTING.md, CODE_OF_CONDUCT.md, issue templates,
  dependabot**: no outside contributors expected.
- **The template's Conventional Commits header**: superseded by the
  house topic form above.

## Acceptance criteria

- [x] A commit with a bad header is rejected by .githooks/commit-msg,
  watched live (probed 2026-12-17: prose and capitalized headers
  rejected at exit 1)
- [x] A commit with a good header but no story footer is rejected,
  watched live (same probe session)
- [x] A staged fake secret is rejected by .githooks/pre-commit,
  watched live (the AWS example key, rejected at the door)
- [x] tools/selftest.sh fires every guard on a real violation and
  passes clean, leaving no trace (20 checks, green through the
  locked runtime)
- [x] Every enforced rule carries its enforcer and proof in
  RULEBOOK.md, the proofs updated to the commits that carry them
  (58735b6, 70ef013, 37510ea)
- [x] CI runs the lint gate, the rulebook check, and the self-test
  on every push, on the locked runtime (wired; the first observed
  run rides the push that carries this story)
- [x] The docs role homes and the plans layer exist, every link
  resolves, and the widened link sweep proves it
- [x] The retroactive DEB-3 record closes the missing-story gap

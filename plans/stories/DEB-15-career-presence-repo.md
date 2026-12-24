# DEB-15: career-presence private repo

As the operator, I want my career materials -- canonical facts,
per-surface guides, and the surface repos themselves -- in one
private repo, so that the topic has a single home a fresh machine
converges to in one clone.

**Status**: doing

## Acceptance criteria

- [ ] Given a fresh machine with GitHub SSH auth, when setup.sh runs,
      then ~/Projects/career-presence exists with docs/ and
      initialized repos/ submodules, and no flat clones of resume,
      funkybooboo, or funkybooboo.github.io.
- [ ] Given a pi session that triggers on a career topic, when the
      career-presence skill loads, then it points at the repo's
      docs/facts.md as the source of truth and still carries the
      playwright/chromium mechanics and safety rails.
- [ ] Given a pushed change inside repos/<surface>, when the pin is
      refreshed and committed, then the parent repo records the
      published SHA.

**Gate**: the operator confirms the private GitHub repo is up with
its README, and that a `git submodule status` in the clone shows all
three surfaces at their published heads.

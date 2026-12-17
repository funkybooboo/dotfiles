# 000617-repo-hooks.sh -- wire the repo's own commit discipline (the erledigen tooling port)
# Installs: -- (nothing into the profile; this is repo state, not machine packages)
# Config:   git config core.hooksPath .githooks (the commit-msg Story footer)
# Enables:  --
# Note: the erledigen repo's tooling, ported to this repo's shape (a
#       bash-migrations repo, no node stack), since grown by the
#       template adoption (DEB-4):
#         tools/rulebook.sh -- the rule->enforcer->proof table in
#                             RULEBOOK.md at the repo root
#         tools/commitlint.sh -- the header and story-footer rules
#         tools/lint.sh    -- the repo's own lint gate (shell syntax,
#                             json, ascii, systemd-analyze, the
#                             grep-c trap scan, the rulebook check)
#         tools/selftest.sh -- the guards fire on real violations
#         tools/mine.sh    -- the correction-commit enumerator
#         .githooks/commit-msg -- every commit cites its story
#       The hooksPath config is MACHINE-local git state, so it rides a
#       migration (the next machine gets the same discipline on its
#       first migrate run).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "repo hooks (commit story discipline)"

_REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

_current=$(git -C "${_REPO_DIR}" config core.hooksPath 2>/dev/null || true)
if [[ "${_current}" == ".githooks" ]]; then
  skip "core.hooksPath (already .githooks)"
else
  if git -C "${_REPO_DIR}" config core.hooksPath .githooks; then
    ok "commit-msg hook wired (every commit cites its story; --no-verify is the recorded escape hatch)"
  else
    warn "failed to set core.hooksPath"
    _add_warning "repo hooks: core.hooksPath not set; commits will not require story footers"
  fi
fi

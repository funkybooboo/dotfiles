#!/usr/bin/env bash
# The repo's own lint gate -- the local mirror of what a CI pipeline
# would check, run on the working tree before any commit.
#
# Read-only; exit code is 1 if any check FAILED.
#
# The checks exist because each one caught or would have caught a real
# defect: bash -n (the 000604 quoting), JSON validity (the seeded rule
# files), ASCII (the standing agent-content rule), systemd-analyze (the
# misplaced OnFailure that the homelab's lint caught and this repo's own
# gate now covers), the grep-c trap scan (rule 9), and the ledger check.
#
# Vendored non-ASCII content (the statechart skill's functional math
# symbols) is allowlisted by path, not by exception.
#
# Usage:
#   tools/lint.sh

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

cd "$REPO_ROOT"

FAIL_COUNT=0

fail() {
    printf '    [FAIL]  %s\n' "$*"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

ok() {
    printf '    [OK]    %s\n' "$*"
}

# 1. Shell syntax: every migration, every tool, every hook.
step "shell syntax (bash -n)"
_bad=0
while IFS= read -r f; do
    bash -n "$f" 2>/dev/null || { fail "bash -n: $f"; _bad=1; }
done < <(ls migrations/[0-9]*.sh tools/*.sh .githooks/* 2>/dev/null)
[ $_bad -eq 0 ] && ok "all shell files parse"

# 2. JSON validity: every tracked .json except known-vendored lock state.
step "json validity"
_bad=0
while IFS= read -r f; do
    python3 -m json.tool "$f" >/dev/null 2>&1 || { fail "json: $f"; _bad=1; }
done < <(git ls-files '*.json')
[ $_bad -eq 0 ] && ok "all tracked json valid"

# 3. ASCII: tracked text files, minus the vendored-math allowlist.
step "ascii (agent-written content)"
_bad=0
while IFS= read -r f; do
    case "$f" in
    skills/statechart/*|*statechart*) continue ;; # vendored: functional math symbols by design
    root/home/.config/starship.toml|root/home/.config/fish/conf.d/03-tools.fish|root/home/.config/wiremix/wiremix.toml) continue ;; # operator-authored prompt/UI glyphs by design
    esac
    if LC_ALL=C grep -qP '[^\x00-\x7F]' "$f" 2>/dev/null; then
        fail "non-ascii: $f"
        _bad=1
    fi
done < <(git ls-files | grep -E '\.(sh|md|lua|json|conf|fish|toml|yml|txt)$')
[ $_bad -eq 0 ] && ok "agent-written content is ascii-clean"

# 4. systemd-analyze: every tracked unit (the check that catches
#    misplaced keys before deploy -- the OnFailure lesson).
step "systemd units (systemd-analyze verify)"
_bad=0
while IFS= read -r u; do
    # missing CT-side executables are expected in the repo and ignored;
    # only real unit errors count
    if systemd-analyze verify "$u" 2>&1 | grep -vE "Executable .* missing|Failed to lookup|does not exist" | grep -q .; then
        fail "unit: $u"
        _bad=1
    fi
done < <(git ls-files 'root/etc/systemd/system/*.service' 'root/etc/systemd/system/*.timer' 'root/home/.config/systemd/user/*.service' 'root/home/.config/systemd/user/*.timer')
[ $_bad -eq 0 ] && ok "all tracked units verify clean"

# 5. The grep-empty trap (rulebook rule 9): any `grep -c` inside a
#    command substitution or arithmetic context must carry `|| true`.
step "grep-c trap scan (rule 9)"
_bad=0
while IFS= read -r line; do
    f=$(printf '%s' "$line" | cut -d: -f1)
    n=$(printf '%s' "$line" | cut -d: -f2)
    content=$(sed -n "${n}p" "$f")
    case "$content" in
    *'|| true'*|*'|| {*'*) continue ;;
    *) fail "grep -c without or-true: $f:$n -- $content" ; _bad=1 ;;
    esac
done < <(grep -rn 'grep -c' migrations/ .githooks/ 2>/dev/null | grep -E '\$\(|_COUNT=|=' | grep -v '|| true')
[ $_bad -eq 0 ] && ok "no unguarded grep -c in command-substitution contexts"

# 6. The rule ledger: every rule has an enforcer and a live proof.
step "rule ledger"
if tools/ledger.sh check; then
    :
else
    fail "ledger check"
fi

# Verdict.
step "verdict"
if [ "$FAIL_COUNT" -gt 0 ]; then
    printf 'LINT: FAILURES ABOVE (%s)\n' "$FAIL_COUNT"
    exit 1
fi
printf 'LINT: all green\n'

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
# gate now covers), the grep-c trap scan (rule 9, migrations and tools
# alike), the rulebook check, and the docs checks (drift: count, links,
# duplicate numbers; truth: phantom references, coverage -- DEB-3,
# whose first run fired on every class at once), plus the repo-prose
# link sweep (every tracked doc's relative links resolve -- the DEB-4
# widening; deployed content under root/ is not the repo's prose).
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
    # The check's teeth are unit-content defects: unknown keys,
    # misplaced directives, unparsable values (the OnFailure lesson).
    # Everything verify says about the VERIFY ENVIRONMENT is noise,
    # filtered twice:
    #   - scope: only lines naming THIS unit count. verify walks the
    #     dependency closure, and the machine's own units ride along
    #     with their own warnings -- on the CI runner that was
    #     walinuxagent's and xfs_scrub's removed-option lines, red
    #     on every unit whose closure reached them.
    #   - wording: CT-side executables and machine-provided targets
    #     never exist in a checkout, so "is not executable" (any
    #     errno: missing, permission) and "Unit ... not found" fire
    #     on every machine but the deployed one.
    # The output is captured, never piped into the if: under pipefail
    # a verify that flags anything exits 1, and the old pipe form
    # swallowed exactly those failures -- green locally while CI sat
    # red on a failing set nobody could explain (2026-12-24). The
    # surviving lines print with the failure: the gate does not
    # swallow its own evidence.
    _out=$(systemd-analyze verify "$u" 2>&1 \
        | grep -F "$(basename "$u")" \
        | grep -vE "Executable .* missing|Failed to lookup|does not exist|is not executable|Unit .* not found" || true)
    if [ -n "$_out" ]; then
        fail "unit: $u"
        printf '%s\n' "$_out" | sed 's/^/            /'
        _bad=1
    fi
done < <(git ls-files 'root/etc/systemd/system/*.service' 'root/etc/systemd/system/*.timer' 'root/home/.config/systemd/user/*.service' 'root/home/.config/systemd/user/*.timer')
[ $_bad -eq 0 ] && ok "all tracked units verify clean"

# 5. The grep-empty trap (rulebook: grep exits 1 on zero matches): any
#    `grep -c` inside a command substitution or an assignment must carry
#    `|| true` -- in migrations, tools, and hooks alike (DEB-4 widened
#    the sweep from migrations-only to the whole guard surface).
step "grep-c trap scan"
_bad=0
while IFS= read -r line; do
    f=$(printf '%s' "$line" | cut -d: -f1)
    n=$(printf '%s' "$line" | cut -d: -f2)
    content=$(sed -n "${n}p" "$f")
    case "$content" in
    *'|| true'*|*'|| {*'*) continue ;;
    *)
        fail "grep -c without or-true: $f:$n -- $content"
        _bad=1
        ;;
    esac
done < <(grep -rn 'grep -c' migrations/ tools/ .githooks/ 2>/dev/null | grep -E '\$\(|=[^=]' | grep -v '|| true')
[ $_bad -eq 0 ] && ok "no unguarded grep -c in command-substitution contexts"

# 6. Docs drift: the docs must agree with the migration tree. All three
#    of these drifted silently before the check existed (the 2026-12-16
#    docs audit found them): the stated count said 169 against 179 on
#    disk, the README linked a generated-not-tracked file, and two
#    migrations shared the number 000329.
step "docs drift (count, links, numbers)"
_bad=0

# 6a. The migration count stated in docs/operator/migrations.md must match disk.
_count_doc=$(grep -oE '[0-9]+ migrations' docs/operator/migrations.md | head -1 | cut -d' ' -f1 || true)
_count_disk=$(ls migrations/[0-9][0-9][0-9][0-9][0-9][0-9]-*.sh 2>/dev/null | wc -l)
if [ "$_count_doc" != "$_count_disk" ]; then
    fail "migration count: docs/operator/migrations.md says ${_count_doc:-none}, disk has ${_count_disk}"
    _bad=1
fi

# 6b. Relative markdown links must resolve to files that exist, in
#     every tracked doc that is the repo's own prose (deployed content
#     under root/ is somebody else's tree -- vendored skills, shipped
#     configs -- and not this gate's to judge). External URLs, mailto,
#     and same-page anchors are skipped.
while IFS= read -r _pair; do
    _file=${_pair%%:*}
    _target=${_pair#*:}
    if [ ! -e "$_target" ]; then
        fail "doc link: $_file -> $_target"
        _bad=1
    fi
done < <(
    for _f in $(git ls-files '*.md' | grep -v '^root/'); do
        _dir=$(dirname "$_f")
        grep -oE '\]\([^)]+\)' "$_f" 2>/dev/null \
            | tr -d ']()' \
            | grep -vE '^https?://|^mailto:' \
            | while IFS= read -r _t; do
                _t=${_t%%#*}
                [ -n "$_t" ] || continue
                case "$_dir" in
                .) _p="${_t#./}" ;;
                *) _p="$_dir/$_t" ;;
                esac
                printf '%s:%s\n' "$_f" "$_p"
              done
    done
)

# 6c. One migration per number: a duplicated NNNNNN prefix breaks the
#     numbering convention and makes concern ranges ambiguous.
_dup=$(ls migrations/[0-9][0-9][0-9][0-9][0-9][0-9]-*.sh 2>/dev/null \
    | sed 's#.*/\([0-9]\{6\}\)-.*#\1#' | sort | uniq -d)
if [ -n "$_dup" ]; then
    fail "duplicate migration number(s): $(echo "$_dup" | tr '\n' ' ')"
    _bad=1
fi
[ $_bad -eq 0 ] && ok "docs agree with the migration tree"

# 7. The rulebook: every rule has an enforcer and a live proof, and
#    the table is never empty (the vacuous-pass scar lives in
#    tools/rulebook.sh's header).
step "rulebook"
if tools/rulebook.sh check; then
    :
else
    fail "rulebook check"
fi

# 8. Docs truth: every migration number referenced in the docs must exist
#    in the tree (DEB-3: docs still described 000587-weasis after 000602
#    retired it -- a phantom reference reads as live software).
step "docs truth: referenced migrations exist"
_bad=0
while IFS= read -r n; do
    [ -n "$n" ] || continue
    ls migrations/"$n"-*.sh >/dev/null 2>&1 || { fail "docs reference $n but no migrations/$n-*.sh exists"; _bad=1; }
done < <(grep -hoE '\b000[0-9]{3}\b' README.md docs/operator/*.md 2>/dev/null | sort -u)
[ $_bad -eq 0 ] && ok "every referenced migration exists"

# 9. Docs truth: every migration in the tree must appear in
#    docs/operator/migrations.md (DEB-3: roughly a hundred migrations had never been
#    documented at all -- the notes section is now complete, and this check
#    keeps it that way).
step "docs truth: every migration documented"
_bad=0
while IFS= read -r f; do
    _n=$(basename "$f" | cut -c1-6)
    grep -q "$_n" docs/operator/migrations.md 2>/dev/null || { fail "$_n undocumented: $(basename "$f")"; _bad=1; }
done < <(ls migrations/[0-9]*.sh 2>/dev/null)
[ $_bad -eq 0 ] && ok "all migrations documented"

# Verdict.
step "verdict"
if [ "$FAIL_COUNT" -gt 0 ]; then
    printf 'LINT: FAILURES ABOVE (%s)\n' "$FAIL_COUNT"
    exit 1
fi
printf 'LINT: all green\n'

#!/usr/bin/env bash
# The guards' self-test: fire every check on a real violation, then
# watch the full gate pass clean.
#
# The rulebook contract says a check nobody watched fire is a guess
# -- this script makes watching it a command. CI runs it on every
# push; any change to a guard runs it before landing.
#
# What it proves, in this repo's own rules: commitlint rejects each
# bad message shape and accepts the house forms (story header, topic
# header, story footer, multi-story footer, merge passthrough); the
# rulebook check fails on an empty table, a broken row, an expired
# exemption, and passes on the real one; the lint gate fails on a
# real shell syntax error, a real bad JSON file, a real non-ASCII
# file, a real dangling link, a real unguarded grep -c, and a real
# misplaced unit key (the OnFailure lesson); the link guards refuse
# to link a path onto itself (the extensions/lib trap, 2026-12-29).
# Then the unmodified gate passes green.
#
# The lint section stages temporary bad files so the gate's
# tracked-file scans see them; a trap removes them even when a step
# fails. Nothing else is touched.
#
# Ported from the template's tools/selftest.sh (v2.1.1) and adapted
# to this repo's rules by DEB-4.

set -uo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

PASS_COUNT=0
FAIL_COUNT=0

ok() {
    printf '    [OK]    %s\n' "$*"
    PASS_COUNT=$((PASS_COUNT + 1))
}

bad() {
    printf '    [FAIL]  %s\n' "$*"
    FAIL_COUNT=$((FAIL_COUNT + 1))
}

# expect_fail <name> <command...>: the command must exit non-zero.
expect_fail() {
    local _name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        bad "$_name: expected failure, got success"
    else
        ok "$_name fires"
    fi
}

# expect_pass <name> <command...>: the command must exit zero.
expect_pass() {
    local _name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        ok "$_name passes"
    else
        bad "$_name: expected success, got failure"
    fi
}

# expect_line <name> <substring> : the captured output must contain
# the substring (proves the right check fired, not just any failure).
expect_line() {
    local _name="$1" _sub="$2"
    if printf '%s' "$GATE_OUTPUT" | grep -qF "$_sub"; then
        ok "$_name names the violation"
    else
        bad "$_name: failure output does not name: $_sub"
        printf '%s\n' "$GATE_OUTPUT" | sed 's/^/        /' >&2
    fi
}

TMP=$(mktemp -d)

# The lint-gate section stages bad files; this removes them and the
# staging whatever happens.
cleanup() {
    git -C "$REPO_ROOT" restore --staged \
        tools/selftest-tmp-bad.sh \
        tools/selftest-tmp-trap.sh \
        selftest-tmp-bad.json \
        selftest-tmp-bad.md \
        root/etc/systemd/system/selftest-tmp-bad.service >/dev/null 2>&1 || true
    rm -f "$REPO_ROOT/tools/selftest-tmp-bad.sh" \
        "$REPO_ROOT/tools/selftest-tmp-trap.sh" \
        "$REPO_ROOT/selftest-tmp-bad.json" \
        "$REPO_ROOT/selftest-tmp-bad.md" \
        "$REPO_ROOT/root/etc/systemd/system/selftest-tmp-bad.service"
    rm -rf "$TMP"
}
trap cleanup EXIT

cd "$REPO_ROOT"

# 1. commitlint: the house message rules fire on each bad shape.
step "commitlint"
printf 'update stuff\n' >"$TMP/msg"
expect_fail "rejects a prose header without a topic" \
    tools/commitlint.sh "$TMP/msg"
printf 'Update stuff: a capitalized topic is not a topic\n' >"$TMP/msg"
expect_fail "rejects a capitalized header" \
    tools/commitlint.sh "$TMP/msg"
printf 'DEB-4: the adoption lands\n\nStory: DEB-4\n' >"$TMP/msg"
expect_pass "accepts a story header with its footer" \
    tools/commitlint.sh "$TMP/msg"
printf 'guards: the lint gate grows a link sweep\n\nStory: DEB-4\n' >"$TMP/msg"
expect_pass "accepts a topic header with its footer" \
    tools/commitlint.sh "$TMP/msg"
printf 'guards: the lint gate grows a link sweep\n\nStory: DEB-1, DEB-2\n' >"$TMP/msg"
expect_pass "accepts a multi-story footer" \
    tools/commitlint.sh "$TMP/msg"
printf 'guards: the lint gate grows a link sweep\n' >"$TMP/msg"
expect_fail "rejects a missing story footer" \
    tools/commitlint.sh "$TMP/msg"
printf 'guards: the lint gate grows a link sweep\n\nStory: OPS-74\n' >"$TMP/msg"
expect_fail "rejects a footer with a wrong prefix" \
    tools/commitlint.sh "$TMP/msg"
printf "Merge branch 'feat-ubuntu-support'\n" >"$TMP/msg"
expect_pass "merge headers pass through" \
    tools/commitlint.sh "$TMP/msg"

# 2. rulebook: the registry rules fire on each bad table.
step "rulebook"
printf '# Rulebook\n\n| rule | enforcer | proof |\n|---|---|---|\n' \
    >"$TMP/rb-empty.md"
expect_fail "fails on an empty table" \
    env RULEBOOK_FILE="$TMP/rb-empty.md" tools/rulebook.sh check
printf '# Rulebook\n\n| rule | enforcer | proof |\n|---|---|---|\n| no raw sql | | abc |\n' \
    >"$TMP/rb-broken.md"
expect_fail "fails on an incomplete row" \
    env RULEBOOK_FILE="$TMP/rb-broken.md" tools/rulebook.sh check
printf '# Rulebook\n\n| rule | enforcer | proof |\n|---|---|---|\n| rule | exempt until 2020-01-01 (x) | abc |\n' \
    >"$TMP/rb-expired.md"
expect_fail "fails on an expired exemption" \
    env RULEBOOK_FILE="$TMP/rb-expired.md" tools/rulebook.sh check
expect_pass "passes on the real rulebook" \
    tools/rulebook.sh check

# 3. lint gate: each tracked-file check fires on a real bad file.
step "lint gate (staged violations)"
printf 'if [ then\n' >tools/selftest-tmp-bad.sh
# the || true keeps this generator line out of the gate's own
# grep-c trap scan: the violation string is data, not code
printf 'x=$(grep -c foo README.md)\n' >tools/selftest-tmp-trap.sh || true
printf '{"a":\n' >selftest-tmp-bad.json
{
    printf 'bad [link](./selftest-nothing-here.md) and non-ascii: '
    printf 'caf\xc3\xa9\n'
} >selftest-tmp-bad.md
cat >root/etc/systemd/system/selftest-tmp-bad.service <<'EOF'
[Unit]
Description=selftest staged unit

[Service]
Type=oneshot
ExecStart=/bin/true
OnFailure=selftest-tmp-bad-alert.service
EOF
git add tools/selftest-tmp-bad.sh tools/selftest-tmp-trap.sh \
    selftest-tmp-bad.json selftest-tmp-bad.md \
    root/etc/systemd/system/selftest-tmp-bad.service
GATE_OUTPUT=$(tools/lint.sh 2>&1)
if [ $? -eq 0 ]; then
    bad "lint gate: expected failure with staged violations, got green"
else
    ok "lint gate fires with staged violations"
fi
expect_line "bash -n" "bash -n: tools/selftest-tmp-bad.sh"
expect_line "grep-c trap" "grep -c without or-true: tools/selftest-tmp-trap.sh"
expect_line "json" "json: selftest-tmp-bad.json"
expect_line "ascii" "non-ascii: selftest-tmp-bad.md"
expect_line "link" "doc link: selftest-tmp-bad.md -> selftest-nothing-here.md"
expect_line "systemd unit" "unit: root/etc/systemd/system/selftest-tmp-bad.service"
cleanup
git -C "$REPO_ROOT" restore --staged \
    tools/selftest-tmp-bad.sh \
    tools/selftest-tmp-trap.sh \
    selftest-tmp-bad.json \
    selftest-tmp-bad.md \
    root/etc/systemd/system/selftest-tmp-bad.service >/dev/null 2>&1 || true

# 4. link guards: _common.sh refuses to link a path onto itself.
# The 2026-12-29 defect: a hand dir-symlink inside a link_tree'd
# destination (the live extensions/lib) made link_tree's dest paths
# resolve back into the repo, and link_file's identical-content
# branch replaced the tracked source file with a symlink to its own
# path -- pi's next start read it as a broken extension. The staged
# script is the defect's exact shape; it passes only when the source
# file survives link_tree AND link_dir on itself is a no-op.
step "link guards"
mkdir -p "$TMP"   # section 3's cleanup removed it
cat >"$TMP/link-repro.sh" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
source "$1/migrations/_common.sh"
src="$(mktemp -d)"
dest="$(mktemp -d)"
mkdir -p "$src/nested"
printf 'tracked content\n' >"$src/nested/real.conf"
mkdir -p "$dest"
ln -sfn "$src/nested" "$dest/nested"
link_tree "$src" "$dest"
[[ -f "$src/nested/real.conf" && ! -L "$src/nested/real.conf" ]]
grep -q 'tracked content' "$src/nested/real.conf"
grep -q 'tracked content' "$dest/nested/real.conf"
link_dir "$src/nested" "$src/nested"
[[ -d "$src/nested" && ! -L "$src/nested" ]]
grep -q 'tracked content' "$src/nested/real.conf"
rm -rf "$src" "$dest"
EOF
expect_pass "link_tree/link_dir leave the source intact through a dir symlink" \
    bash "$TMP/link-repro.sh" "$REPO_ROOT"

# 5. The unmodified gate passes clean and leaves no trace.
step "clean pass"
expect_pass "full gate on the unmodified repo" tools/lint.sh
if git -C "$REPO_ROOT" status --porcelain | grep -q selftest-tmp; then
    bad "cleanup: self-test left files behind"
else
    ok "cleanup: no trace left"
fi

# Verdict.
step "verdict"
if [ "$FAIL_COUNT" -gt 0 ]; then
    printf 'SELFTEST: FAILURES ABOVE (%s of %s checks)\n' \
        "$FAIL_COUNT" "$((PASS_COUNT + FAIL_COUNT))"
    exit 1
fi
printf 'SELFTEST: all green (%s checks)\n' "$PASS_COUNT"

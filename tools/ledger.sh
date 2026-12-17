#!/usr/bin/env bash
# Rule->enforcer ledger: add, list, and check.
#
# The ledger is a markdown table under the "## Rule ledger" marker at the
# bottom of docs/migrations.md:
#
#   | rule | enforcer | proof |
#   |---|---|---|
#   | grep counts carry or-true | tools/lint.sh grep-c trap scan | 673ef1e |
#
# check exits 1 on a data row missing any cell, or an exemption whose
# expiry date has passed. A rule with no enforcer and no expiry is a bug
# in the ledger; check is what makes that visible.
#
# Exemptions live in the enforcer cell:
#   exempt until 2027-06-01 (reason: ...; operator-approved)
#
# Usage:
#   tools/ledger.sh add "rule" "enforcer" "proof commit sha"
#   tools/ledger.sh list
#   tools/ledger.sh check
#
# Ported from the erledigen repo's toolkit (the rule->enforcer
# pattern the template repo now carries in tools/ and
# docs/dev/workflows/fix.md), pointed at this repo's rulebook

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

AGENTS="${LEDGER_FILE:-$REPO_ROOT/docs/migrations.md}"
MARKER="## Rule ledger"

usage() {
    die "usage: ledger.sh add \"rule\" \"enforcer\" \"proof sha\" | list | check"
}

ensure_section() {
    if [ ! -f "$AGENTS" ]; then
        printf '# Migrations\n\n%s\n\n| rule | enforcer | proof |\n|---|---|---|\n' \
            "$MARKER" >"$AGENTS"
        return
    fi
    if ! grep -q "^$MARKER" "$AGENTS"; then
        printf '\n%s\n\n| rule | enforcer | proof |\n|---|---|---|\n' \
            "$MARKER" >>"$AGENTS"
    fi
}

table_rows() {
    # data rows only: skip the marker, the header, and the alignment row
    sed -n "/^$MARKER/,\$p" "$AGENTS" \
        | grep -E '^\| ' \
        | grep -v '^| rule ' \
        | grep -v '^|---'
}

case "${1:-}" in
add)
    [ $# -eq 4 ] || usage
    ensure_section
    printf '| %s | %s | %s |\n' "$2" "$3" "$4" >>"$AGENTS"
    note "ledgered: $2"
    ;;
list)
    table_rows
    ;;
check)
    # A vacuous pass is the worst failure mode a check has. The DEB-2
    # port shipped its six seeded rows under a "### Rule ledger" heading
    # while the marker this tool reads is "## Rule ledger" -- table_rows
    # found nothing, and check reported "ledger clean" for days (found
    # during the DEB-3 close-out, 2026-12-16). No rows found is a failure,
    # always.
    _rows=$(table_rows || true)
    if [ -z "$_rows" ]; then
        printf '    [FAIL]  no rows under "%s" -- marker missing or table empty\n' "$MARKER"
        die "ledger check failed: ledger not found (marker '$MARKER' absent or table empty)"
    fi
    _fail=0
    while IFS= read -r row; do
        [ -z "$row" ] && continue
        # three non-empty cells required
        if ! printf '%s' "$row" | grep -qE '^\| [^|]+ \| [^|]+ \| [^|]+ \|$'; then
            printf '    [FAIL]  incomplete row: %s\n' "$row"
            _fail=$((_fail + 1))
            continue
        fi
        # exemption expiry, if present
        _exp=$(printf '%s' "$row" | grep -oE 'exempt until [0-9]{4}-[0-9]{2}-[0-9]{2}' || true)
        if [ -n "$_exp" ]; then
            _date=${_exp#exempt until }
            if [ "$(date +%Y-%m-%d)" \> "$_date" ]; then
                printf '    [FAIL]  exemption expired: %s\n' "$row"
                _fail=$((_fail + 1))
            fi
        fi
    done <<< "$_rows"
    if [ "$_fail" -gt 0 ]; then
        die "ledger check failed: ${_fail} row(s) incomplete or expired"
    fi
    note "ledger clean"
    ;;
*)
    usage
    ;;
esac

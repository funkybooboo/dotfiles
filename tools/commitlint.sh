#!/usr/bin/env bash
# commitlint.sh -- the commit message rules, enforced.
#
# Two rules, in order:
#   1. the header opens with the topic it serves:
#        DEB-4: <what and why>              (a story-serving commit)
#        guards: <what and why>             (a topic-serving commit)
#      The topic is lowercase words and plain separators, then a
#      colon -- the house form every recent header already carries.
#   2. the message carries a footer citing the story it serves:
#        Story: DEB-2
#        Story: DEB-1, DEB-2   (multiple, comma-separated)
#
# Merge, revert, fixup, and squash headers carry their own record
# and pass untouched.
#
# Called by .githooks/commit-msg (wired by migration 000617; a
# fresh clone wires it with one `devenv shell`). The escape hatch
# is --no-verify -- using it is a recorded exemption in
# RULEBOOK.md, not a convenience.
#
# Ported from the template repo's tools/commitlint.sh (v2.1.1) and
# adapted by DEB-4: the house footer rule (000617) is kept and the
# header topic form is new teeth, the same move the homelab made
# in its OPS-74.

set -uo pipefail

# the locked runtime: re-exec under the profile's bash and put its
# tools on PATH (tools/lib.sh; sourced by scripts, never by a shell)
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# The story prefixes this repo uses (see plans/README.md).
STORY_PREFIXES="DEB"

MSG_FILE="${1:-}"
[ -f "$MSG_FILE" ] || exit 0

header=$(head -n1 "$MSG_FILE")

# merge, revert, and autosquash headers carry their own record
case "$header" in
"Merge "*|"Revert "*|"fixup! "*|"squash! "*)
    exit 0
    ;;
esac

_prefix_re=$(printf '%s' "$STORY_PREFIXES" | tr ',' '|')

# 1. The header form: the story it serves, or a lowercase topic.
#    Topic charset: lowercase letters, digits, and the plain
#    separators the house topics already use (slash for paths,
#    dot for file names, plus and ampersand for pairs).
if ! printf '%s' "$header" | grep -qE \
    "^(${_prefix_re})-[0-9]+: .+"; then
    if ! printf '%s' "$header" | grep -qE \
        '^[a-z0-9][a-z0-9 ./,_+&-]*: .+'; then
        cat >&2 <<EOF
commit rejected: the header opens with neither a story nor a topic

    Story form:    DEB-4: <what and why>
    Topic form:    guards: <what and why>

The topic is lowercase words, then a colon -- the house form.
The stories live in plans/stories/ (see plans/README.md).
EOF
        exit 1
    fi
fi

# 2. The story footer: every commit cites the story it serves.
if ! grep -qE "^Story: (${_prefix_re})-[0-9]+(, (${_prefix_re})-[0-9]+)*$" "$MSG_FILE"; then
    cat >&2 <<EOF
commit rejected: no story footer

Every commit cites the story it serves:

    Story: DEB-4

Allowed prefixes: ${STORY_PREFIXES}
The stories live in plans/stories/ (see plans/README.md).
EOF
    exit 1
fi

exit 0

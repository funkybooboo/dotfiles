#!/usr/bin/env bash
# Enumerate correction-shaped commits for the defect loop.
#
# Prints the commits (header + touched files + diffstat) whose messages
# look like corrections: fix/bug/revert/broken/regression/incident/
# repair/workaround/hotfix. The agent reads this output and classifies
# into defect classes; a class counts at two occurrences.
#
# Usage:
#   tools/mine.sh                  # default: 3 months
#   tools/mine.sh "6 months ago"
#
# Ported from the erledigen repo's toolkit.

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

SINCE="${1:-3 months ago}"

from_root() {
    # shellcheck disable=SC2068
    (cd "$REPO_ROOT" && git $*)
}

from_root log --since="$SINCE" --no-merges -E -i \
    --grep='fix|bug|revert|broken|correct|regression|incident|repair|workaround|hotfix' \
    --pretty='format:--- %h %ad %s' --date=short --stat

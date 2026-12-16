#!/usr/bin/env bash
# mine.sh -- enumerate correction-shaped commits for the defect loop.
#
# Prints the commits (header + touched files + diffstat) that look like
# corrections: fix/bug/revert/broken/regression/incident/hotfix in the
# subject. The agent reads this output and does the classification into
# classes; classes count at two occurrences.
#
# Usage: mine.sh ["since"]        default: "3 months ago"
#        mine.sh "3 months ago" | less   # it can be long

set -euo pipefail

SINCE="${1:-3 months ago}"

cd "$(git rev-parse --show-toplevel)"

git log --since="$SINCE" --no-merges -E -i \
  --grep='fix|bug|revert|broken|correct|regression|incident|repair|workaround|hotfix' \
  --pretty='format:--- %h %ad %s' --date=short --stat

# Bash

There are no types, so the first four lines of every script are the type
system.

```bash
set -euo pipefail        # rules 11, 13, 24 -- the whole safety model
IFS=$'\n\t'

declare -r CONFIG=/etc/app.conf       # rule 7
declare -a hosts=(alpha beta)         # rule 4: arrays, never space-joined strings

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT             # rule 8 -- trap is bash's Drop

# Rule 2 -- validate once at the edge, then trust it
[[ ${1-} =~ ^[0-9]+$ ]] || { printf 'usage: %s <count>\n' "$0" >&2; exit 2; }
declare -r count=$1

# Rule 13 -- pipefail plus explicit failure on the whole pipeline
curl -fsSL "$url" | tar -xz -C "$tmp"
```

Rules: `local` in every function, `printf` over `echo`, `[[ ]]` over `[ ]`,
quote every expansion, and run `shellcheck -S style` in CI. Rule 1
substitute: anything past ~50 lines with branching logic should be Python --
bash's ceiling is data modeling, not logic.

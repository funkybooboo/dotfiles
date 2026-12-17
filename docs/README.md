# Documentation index

Each doc answers one question and appears here exactly once, grouped by the reader it serves.

## Role homes

Every doc lives in the home of the role it serves; nothing sits at the docs root but this index.

| Home | Serves | Read when |
|---|---|---|
| [`operator/`](./operator/) | the one who runs debbie with this repo -- the operator | you are installing, migrating, or running the machine |
| [`dev/`](./dev/) | the one who writes changes into the repo (the operator's agents included) | you are about to change this repo |

The developer home, by when you would read it:

| Read | When |
|---|---|
| [`dev/workflows/README.md`](./dev/workflows/README.md) | meeting the repo's way of working for the first time |
| [`dev/workflows/plan.md`](./dev/workflows/plan.md) | before proposing or starting any piece of work |
| [`dev/workflows/build.md`](./dev/workflows/build.md) | before writing a migration or a config change |
| [`dev/workflows/ship.md`](./dev/workflows/ship.md) | when acceptance criteria pass |
| [`dev/workflows/fix.md`](./dev/workflows/fix.md) | when something breaks, fails a check, or gets corrected |
| [`dev/workflows/operate.md`](./dev/workflows/operate.md) | before a migrate run, or when the machine drifted from the repo |
| [`dev/standards/writing.md`](./dev/standards/writing.md) | before writing prose into any file |
| [`dev/standards/code.md`](./dev/standards/code.md) | while writing a migration, script, or tracked config |
| [`dev/standards/verify.md`](./dev/standards/verify.md) | before claiming something works |
| [`dev/standards/documentation.md`](./dev/standards/documentation.md) | before adding or editing a doc |
| [`dev/guides/`](./dev/guides/) | changing a part whose moving pieces are not obvious |

The operator home, by when you would read it:

| Read | When |
|---|---|
| [`operator/install.md`](./operator/install.md) | installing onto a bare machine, or re-installing |
| [`operator/migrations.md`](./operator/migrations.md) | how the migration run works, writing one, snapshots and rollback |
| [`operator/packages.md`](./operator/packages.md) | choosing an install tier; when nix is the right one |
| [`operator/secrets.md`](./operator/secrets.md) | the vault, `secretmgr`, what never lands in git |
| [`operator/nas_and_gaming.md`](./operator/nas_and_gaming.md) | sync timers, Steam and Proton |
| [`operator/contents.md`](./operator/contents.md) | the repository layout and the scripts it ships |
| [`operator/hyprland.md`](./operator/hyprland.md) | before touching the Hyprland/Quickshell/Waybar config, or when a keybind, drag, tray, or notification misbehaves |

Everything the repo enforces is registered in [`RULEBOOK.md`](../RULEBOOK.md).
Decisions already made are ADRs in [plans/adrs/](../plans/adrs/README.md); decisions not yet made are [plans/open-questions.md](../plans/open-questions.md).

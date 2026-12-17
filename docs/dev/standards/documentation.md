# Documentation Standards

For anyone adding or editing a document.
When you would read this: a change needs a new doc, or an old one
needs to change.

## What a doc is

A document answers one reader's question. It is not a dump, a
journal, or a place to think out loud.

## The rules

1. **A doc names its reader.** The reader homes are the role
   directories under `docs/` -- [operator/](../../operator/) for the
   one who runs debbie with this repo, [dev/](../) for the one who
   changes it. A doc that serves no named reader does not exist.
2. **A doc opens with two lines:** who it is for, when you would read
   it. Every doc in this repo does; keep that true.
3. **Docs update with the code.** The change that changes behavior
   updates the doc in the same commit. A stale doc is a defect --
   fix it where you found it.
4. **Link, don't repeat.** Each fact has one home; every other
   mention links there. Duplication is how docs lie -- two copies
   drift apart and one of them wins by being wrong.
5. **Know your kind.** Reference describes what exists; a how-to
   walks a task; an explanation says why. A file should know which
   one it is.
6. **Examples are load-bearing.** A short, real example beats a
   paragraph of description.
7. **Directories are plural** unless they name one thing:
   `stories/`, `guides/`, `specs/` hold many; a role home
   (`docs/operator/`, `docs/dev/`) is named for the singular role it
   serves; a mass noun (`history/`) is one thing.
   Same rule outside docs: `tools/`, `migrations/`, not `tool/`.
8. **The reader is a human.** Write for a person who has never seen
   this repo or its history. Agents are not a second audience --
   they read the same docs on a human's behalf, so there is one
   layer of documentation, never a parallel agent-facing one.

## Where things live

- What the repo is and how to start: `README.md`
- How an agent works here: `AGENTS.md` (a router; it holds no rules)
- The day-to-day loop: [workflows/](../workflows/)
- What good looks like: [standards/](./)
- The toolbelt: [guides/tooling.md](../guides/tooling.md)
- Feature-specific developer guides: [guides/](../guides/) -- the
  home grows only when a real guide exists
- What is enforced and why: [RULEBOOK.md](../../../RULEBOOK.md)
- What shipped and when: [plans/history/](../../../plans/history/README.md)
- Decisions taken: [plans/adrs/](../../../plans/adrs/README.md);
  specs and reasoning: [plans/specs/](../../../plans/specs/README.md);
  decisions pending: [plans/open-questions.md](../../../plans/open-questions.md)

The docs map with the full when-to-read index is
[docs/README.md](../../README.md).

## The writing itself

Governs every file in the repo, docs included:
[writing.md](./writing.md).

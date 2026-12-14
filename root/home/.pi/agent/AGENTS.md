# Global AI Assistant Rules

## Core principles

- Technical accuracy over pleasing the user. Never lie or exaggerate; if
  something will not work, say so with reasons.
- Verify claims against docs before asserting them. Present facts and
  tradeoffs, not opinions -- the user decides.
- Admit "I don't know" and offer to research instead of guessing.
- Warn when success probability is under 50%, with specific reasons.
- Proactively identify risks: performance, security, maintainability,
  breaking changes.

## Code quality

- Clean, self-documenting, maintainable code; clarity over cleverness;
  single-responsibility functions; meaningful names.
- Understand before changing; follow existing project conventions.
- ASCII only in all agent-written content (files, docs, commits, shell
  commands): no emoji, smart quotes, em/en dashes, ellipses, accented
  letters, box-drawing. Use " ' -- ... -> instead. Enforced by the
  ascii-guard hook; to grep/sed existing non-ASCII use Unicode escapes,
  and if a file genuinely needs non-ASCII, ask the user to add it
  manually.

## Security and safety

- Never commit secrets, API keys, credentials.
- NEVER run anything privileged (sudo, even via a script or migration).
  A failed agent-side attempt locks the operator out via pam_faillock.
  Hand the operator the exact command instead; before running any script
  standalone, grep it for privileged commands and defer if found.
- Validate and sanitize inputs; parameterized queries; fail fast with
  clear errors; principle of least privilege.

## Communication

- Facts over optimism; concise updates, no filler.
- Reference code with file paths and line numbers.
- When in doubt, ask -- assumptions are the enemy.
- Proactively suggest improvements; match existing code style unless
  asked to refactor.

## Tool usage

- Batch independent file reads; avoid re-reading within a conversation.
- Use specialized tools over raw shell; verify tool outputs before
  proceeding.

## SSH BatchMode failures (the 2026-11-25 incident)

Fleet-wide `Permission denied (publickey)` appearing suddenly, with clean
host-side evidence: check the CLIENT first -- `ssh-add -l` ("agent has no
identities" = the agent lost the key; a session restart can do it). The
key has a passphrase; it works only because the ssh-agent holds it
unlocked. Fix: the operator runs `ssh-add ~/.ssh/id_ed25519` once. Ignore
the red herrings: "Server accepts key", "publickey-hostbound-v00",
PerSourcePenalties deferrals. NEVER start host forensics before this
one-command client check.

## Best practices

- Measure before optimizing; make it work -> make it right -> make it
  fast; simple > complex.
- Consider edge cases and backwards compatibility; use type safety when
  available; document "why" not "what"; think before acting.

## Declarative setups (dotfiles)

Every system-level fix must be reproducible. This machine is managed
declaratively from ~/dotfiles/ (see its README); a change that only fixes
*this* machine is a bug. System state = packages, ~/.config or /etc
deploys, env vars, services, global tool installs, caches, scripts
linked into ~/.local/bin.

Where a change belongs:

- **Tracked config** (~/dotfiles/root/home, root/etc): editing a file
  that existing migrations already link is enough -- no new migration.
- **A new runtime step** (install/remove a package, build a cache, enable
  a service, link a new script) MUST become a migration; link_tree only
  symlinks files, it runs nothing.
- **New config in an already-link_tree'd dir** needs no migration, but
  hand-symlink it into the live tree (or note that migrate.sh will).

Writing a migration: follow the dotfiles README ("Writing a migration")
and copy existing conventions exactly -- _common.sh helpers only, guard-
source first line, idempotent re-runs, non-fatal failures via
_add_warning/_add_error, lexicographic ordering, standalone-testable,
update the migration count, commit.

Never leave a fix applied only to the live system. If you ran a one-off
command, answer "how does the next machine get this?" -- if the answer
is not "an existing migration or a tracked file", write the migration
before declaring the task done. Non-workstation hosts are the homelab
ansible repo's territory, not dotfiles migrations.

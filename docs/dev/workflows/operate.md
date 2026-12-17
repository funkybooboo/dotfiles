# Operate

For anyone who keeps debbie running with this repo.
When you would read this: before a migrate run, when the machine
drifted from the repo, or during an incident.

The principle is the one the rest of the repo runs on: the repo is the
source of truth. The machine converges to it; hand edits on the live
tree do not survive (the symlinked `root/home/` is the one place
where a hand edit is a repo edit, by design). Change the repo, then
converge the machine to it.

## Converge

- **`migrate.sh` is the converge.** Idempotent, snapshot-gated
  (btrfs pre/post pairs, aborting off btrfs), ordered, summarized.
  It owns software and configuration; it knows nothing about
  accounts.
- **`setup.sh` is the account side.** Secrets, project repos, NAS
  sync -- the parts that need a browser and a login.
- **Privileged steps belong to the operator.** Migrations and tools
  never run sudo; anything needing root is handed over as the exact
  command. The one standing exception pattern: a migration may
  prompt elevation once (`sec --deep`) and only for read-only
  checks.
- **Never destroy the only copy on the way to replacing it.**
  Extract before wipe; adopt-before-link for versioned state, so a
  rewritten generated file can never silently revert the repo's
  version.

## Observe

- `sec` is the one-screen security posture; `sec --deep` adds the
  privileged checks. `usb` is the USBGuard surface,
  `opensnitch-ui` the firewall's.
- The maintenance cadence is the migrate run itself: software rolls
  forward every run, and the run's summary is where a warning is
  expected to appear -- a warning that never reached the summary
  once sent the operator probing by hand, and the
  summary-completeness rule exists because of it.
- The nix substitution caps are honest posture, not superstition:
  the tunnel path kills parallel flows (proven by experiment), so
  the warning carries its cause every run until the router-side fix
  lands.

## Incident

- Stabilize first, then diagnose.
- The incident gets a dated record in
  [plans/history/](../../../plans/history/) like any shipped story:
  what was felt, what was found, what fixed it.
- Then the reflex: the defect is a class -- fix the class, prove the
  check fires, record the rulebook row ([fix.md](./fix.md)). A
  postmortem that ends without a new guard is a eulogy.

The project's needs trump the template: adapt this workflow, but keep
the repo the source of truth.

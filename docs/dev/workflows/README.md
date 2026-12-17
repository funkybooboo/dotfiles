# Workflows

For anyone meeting this repo's way of working for the first time.
When you would read this: before the first piece of work, or when the
workflow files make sense individually but the shape they form is
unclear.

From first principles, this repo is a machine that turns intentions
into shipped improvements for debbie and her operator, without
regressions. Day to day, that is one outer loop, run over and over:

```
      intend ---------> build ---------> verify ---------> ship
         ^                |                |                |
         |                |                |                |
         |                v                v                v
     plan the next      the migration     guards judge      story flips done,
     piece of work       + the config      (hooks/CI),       the dated record
         ^                |             green = go          lands
         |                |                |                   |
         +----------------+----------------+-------------------+
                          learn: every defect upgrades the guards
```

Four states, each owned by one document:

| State | The document |
|---|---|
| Intend | [plan.md](./plan.md) |
| Build | [build.md](./build.md) |
| Ship | [ship.md](./ship.md) |
| Learn | [fix.md](./fix.md) |

Operate is the fifth state, the one that keeps what shipped running
on the machine: [operate.md](./operate.md), the migrate runs and the
security posture.

Verify is not a state you enter -- it is the floor under every other
one: the hooks and CI run the same gate on every commit and push, and
green means go, red stops work ([the assembly](../guides/tooling.md)).

Two recorders cut across every state, invoked from wherever they are
needed:

- **Decide** -- a significant choice becomes an ADR right where it
  happens ([plans/adrs/](../../../plans/adrs/README.md)).
- **Document** -- the docs update in the same change that changes
  behavior ([documentation.md](../standards/documentation.md)).

A day in the life, one pass through the loop:

- Read the roadmap's top.
- No story there? Plan writes one.
- Build is a migration edit plus a config change, the hooks firing
  on every commit.
- CI judges the push -- red is not a nuisance, it is Fix doing its
  job.
- Ship flips the story done, the dated record lands, and the
  roadmap's next story is already queued.
- Anything that went wrong on the way taught the rulebook something,
  so the next pass through the loop cannot repeat it.

The project's needs trump the template: adapt the loop, but keep a
loop.

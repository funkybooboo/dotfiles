# DEB-3: the docs made truthful

As the operator, I want the docs to be the source of record for the
migration tree -- the stated count true, every reference real, every
migration documented -- so that the docs can be trusted without
cross-checking them against disk.

**Status**: done (2026-12-16)

This story file is a retroactive record, written 2026-12-17 during
DEB-4's close-out: the work landed and the guards already cite the
number, but the story file was never written. The number was taken;
the record now exists.

## What shipped

- **The audit found every drift class at once**: the stated count
  said 169 against 179 on disk, a README link pointed at a
  generated-not-tracked file, two migrations had shared a number,
  the docs still described a retired migration as live software, and
  roughly a hundred migrations had never been documented at all.
- **docs/migrations.md (now docs/operator/migrations.md) became the doc
  of record**: complete notes
  coverage, the count true, the phantom references gone.
- **The lint gate grew teeth for it**: the drift checks (count,
  links, unique numbers) and the truth checks (no phantom
  references, full coverage), both proven on the pre-fix docs.
- **The ledger's vacuous pass was found and fixed**: the check had
  read a marker that moved, found nothing, and reported clean for
  days. The empty-table guard landed -- a check that finds nothing
  fails, never passes.

## Acceptance criteria

- [x] The stated count matches disk; every doc link resolves; every
  migration number is unique
- [x] No phantom references; every migration in the tree documented
- [x] The drift and truth checks fire on the pre-fix docs (proof:
  6a001c0)
- [x] The ledger check fails on an empty table (proof: 3460a78)

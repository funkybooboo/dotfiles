# DEB-10: the supply chain gets eyes -- CVE signal, trust table, cadence

As the operator, I want the software supply chain closed into a loop --
known-vulnerability signal against what is actually installed, every
acquisition's trust level on the record, and an update cadence driven by
signal -- so that "where it comes from and how we update" has better
guarantees than habit.

**Status**: doing

## Acceptance criteria

- [ ] Given the CVE blindness, when 000621 runs, then arch-audit
      (official extra repo, tier 1) is installed, `sec` shows an
      installed-packages CVE row (HIGH/CRIT flagged), and a nightly
      timer phones the existing ntfy topic on CRITICAL ONLY -- HIGH
      sits in the row, because phoning on tracker lag trains the
      operator to ignore the phone.
- [ ] Given the docs pass, when the inventory is taken, then
      packages.md carries a per-app trust table -- one row per
      tier-2/tier-5 app, its tier and WHY, signature status where a
      release key exists, nixpkgs availability where tier 3 beats
      unsigned tier 2 -- written as decisions, not a recurring
      report (the OPS-59 lesson).
- [ ] Given the trust table, when an app has a stronger-tier option,
      then the migration to that tier either happens or the choice
      not to is recorded in its row.
- [ ] Given the cadence gap, when the docs pass lands, then
      packages.md states the update discipline in one line: roll
      forward on signal (CRITICAL phone, HIGH at the next look),
      not on vibes.
- [ ] Given the honesty requirement, when the docs describe
      arch-audit, then they say what it IS: the Arch security
      tracker's triaged feed against pacman -Q -- the best tier-1
      signal available, not omniscience.
- [ ] Given the parked fifth item, when the story closes, then the
      roadmap records the native-app sandboxing arc (bubblejail-class
      hardening of the big unsandboxed natives) as a future option
      with its cost named, not scheduled.

# History

The story of this repo: what has happened, in order.
Each shipped story has its own dated record in this directory; this
file carries the flow that connects them.
When you would read this: wondering how debbie's repo got here, or
placing a dated record in its era.

## The hand-rolled years (before 2026-12)

A thousand commits of migrations for one Arch machine: software
installs, config links, kernels and bootloader edits, each idempotent
and numbered, run in order by the migration engine. No planning
layer, no guards -- the conventions lived in the operator's head and
the docs' habits.

## The lockdown and the tooling era (2026-12-15/16)

[DEB-1](2026-12-15-DEB-1.md) locked debbie down: USBGuard,
OpenSnitch, AIDE, the auditd extension, and Secure Boot staged
(000613) -- the workstation leg of the fleet lockdown, sibling to the
homelab's OPS-69.
[DEB-2](2026-12-15-DEB-2.md) made the maintenance runs honest: the
erledigen tooling ported into this repo's shape (the lint gate, the
rule ledger, the story-footer hook), waits that report liveness,
warnings that reach the summary, the nvim layers rolled forward on
every migrate run.
[DEB-3](2026-12-16-DEB-3.md) made the docs truthful: the migration
notes complete, the count real, the lint gate enforcing it, and the
ledger's vacuous pass found and killed.

## The house shape (2026-12-17)

The template adoption: the repo joins the shape the homelab took
through its OPS-74..78 series -- commitlint, the rulebook at the
root, the guards' self-test, docs role homes, the plans layer, the
locked runtime, CI. The record:
[2026-12-17-DEB-4.md](2026-12-17-DEB-4.md); the story:
[DEB-4](../stories/DEB-4-template-adoption.md).

## The wallet leg (2026-12-18)

The operator's Nano S Plus joins the declarative fold: Ledger Live
via the nix tier, Ledger's udev rule, and the launcher entry nix
never installs by itself -- plus the 000602 broken-symlink guard
fix found on the way. The record:
[2026-12-18-DEB-6.md](2026-12-18-DEB-6.md); the story:
[DEB-6](../stories/DEB-6-ledger-live.md).

## The USB decision panel (2026-12-18)

USBGuard's decision becomes a centered overlay with Allow/Keep
buttons -- its own system, not a notification -- riding a spool file
and an argument-less IPC call around two 0.3.2 CLI traps, with the
passive notifier (000611) retired underneath it. The record:
[2026-12-18-DEB-7.md](2026-12-18-DEB-7.md); the story:
[DEB-7](../stories/DEB-7-usbguard-prompt.md).

## The manager window (2026-12-18)

The onyks-os USBGuardGUI joins as the on-demand manager -- pinned at
v0.2.1, audit-gated, exempt from the sources auto-roll -- after a
live comparison retired and then restored the panel within the hour:
the panel owns decisions, the GUI owns management. The record:
[2026-12-18-DEB-8.md](2026-12-18-DEB-8.md); the story:
[DEB-8](../stories/DEB-8-usbguard-gui.md).

## The supply-chain eyes (2026-12-18)

The machine learns what is known-vulnerable about what it runs:
arch-audit against pacman -Q, a nightly gate that phones on
CRITICAL only, every runner session ending on sec's verdict, and --
shaped by the same arc -- convention 10's final form plus a trust
table that holds acquisition decisions with their evidence. The
record:
[2026-12-18-DEB-10.md](2026-12-18-DEB-10.md); the story:
[DEB-10](../stories/DEB-10-supply-chain.md).

## The lockdown's last step (2026-12-18)

The operator's physical trip: Secure Boot enrolled (firmware
Setup Mode, then `sbctl enroll-keys -m`), verified live -- the
step DEB-1 held back on purpose is done, and nothing on the
machine waits on a physical step. The record:
[2026-12-18-secure-boot-enrollment.md](2026-12-18-secure-boot-enrollment.md).

## The desktop corners (2026-12-23)

Two Thunar right-click actions that had never worked turned out
to be missing parts, not broken ones: an archive plugin that had
never been installed, and a terminal category with nothing behind
it since exo dropped its helpers database. Both gates passed live
off the operator's own right-click. The record:
[2026-12-23-DEB-11.md](2026-12-23-DEB-11.md); the story:
[DEB-11](../stories/DEB-11-thunar-right-click.md).

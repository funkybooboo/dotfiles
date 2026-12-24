# DEB-9: USBGuardGUI fork -- notifications worth making decisions on

As the operator, I want the onyks-os USBGuardGUI's notification flow
upgraded (on a funkybooboo fork, offered back upstream) until a
blocked-device decision from a notification is as good as the
centered panel -- so the GUI can own the whole USB surface by merit
and the custom QML panel can retire.

**Status**: in flight -- the maintainer endorsed the opt-in notification-button
design (issue #86, 2026-12-23) and PR #93 carries it
(notify-offer-permanent, DCO-signed, fork-pinned). The live-drive verdict
on the decision surface landed 2026-12-24: the notification path works
end to end on the real daemon, but a notification is structurally unfit
as THE decision surface -- it lives at the mercy of the notification
daemon, and with notifications muted the prompt silently vanishes
(observed live, device left blocked with no prompt). The refined goal,
now the operator's stated target: USBGuardGUI behaves as OpenSnitch's
sibling -- resident tray icon, its OWN popup window when a decision is
needed, tray click opens the GUI. Next step is design-first: an upstream
issue proposing the owned decision popup, reusing the same limits (HID,
locked, identity guard) and the same action path. The QML panel (000619)
keeps the decision role until that popup ships and wins the drive.

## Acceptance criteria

- [ ] Given the design-first rule, when work starts, then an upstream
      issue lands FIRST proposing the design (action choices on the
      insert notification, notification options as GSettings, a
      livable resident mode as a first-class topic) -- after reading
      their CONTRIBUTING.md and AI_POLICY.md and following both.
- [ ] Given a maintainer-endorsed design, when the fork carries the
      work, then sources/USBGuardGUI points at the funkybooboo fork
      (the 99/lazymusic/lazycsv pattern), the pin still never moves
      unaudited (10b exemption holds), and every commit carries the
      DCO Signed-off-by their project requires.
- [ ] Given the fork's build, when it is driven daily, then `make
      verify` (their gate) passes on every commit and the pin's
      rebuild rides the 000540 stamp pattern.
- [ ] Given the upgraded notification flow, when it is driven live
      and LIKED (the operator's verdict, not the code's), then the
      custom QML panel's legs (000619) retire via a supersede
      migration -- the GUI owns decisions and management, no seam.
- [ ] Given the work is done, when the PR is ready, then it goes
      upstream with the design conversation linked, and the
      submodule pin follows wherever the operator decides (fork
      until merged, upstream tag after).

Out of scope: nothing on this machine changes until the live-drive
verdict -- the panel keeps the decision role for as long as the
operator prefers it.

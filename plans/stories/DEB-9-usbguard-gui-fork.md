# DEB-9: USBGuardGUI fork -- notifications worth making decisions on

As the operator, I want the onyks-os USBGuardGUI's notification flow
upgraded (on a funkybooboo fork, offered back upstream) until a
blocked-device decision from a notification is as good as the
centered panel -- so the GUI can own the whole USB surface by merit
and the custom QML panel can retire.

**Status**: planned -- the design issue is up:
https://github.com/onyks-os/USBGuardGUI/issues/86 (posted as funkybooboo,
2026-12-18). Implementation waits on the maintainer's read, exactly
as their CONTRIBUTING prescribes: feedback before code.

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

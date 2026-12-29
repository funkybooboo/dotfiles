# DEB-9: USBGuardGUI fork -- decisions owned by the application

As the operator, I want the onyks-os USBGuardGUI carrying my fork's
OpenSnitch-parity flow -- an owned popup window as the one decision
surface, no notification-daemon dependency -- until a blocked-device
decision is as good as the centered panel, so the GUI can own the
whole USB surface by merit and the custom QML panel can retire.

**Status**: the fork is the delivery path. Upstream said no twice:
the roadmap lists blocking popups among ideas deliberately not
adopted, and #94 (2026-12-25) declined the owned popup again with
real grounds (focus steal by a stray Enter, GNOME Wayland reach)
while counter-proposing a tray NeedsAttention state. The operator
disagreed -- a signal the host can decline to render is not a
decision surface; OpenSnitch's model, the reference all along, owns
its dialog -- and said so on the record (the 2026-12-28 comment on
#94). The tray counter-proposal was declined too: OpenSnitch has no
such leg, and parity is the goal.

The fork's layout (000622): funkybooboo/USBGuardGUI, `main` a
strict mirror of upstream (setup.sh 10a), all work on the
`opensnitch` branch, the sources/USBGuardGUI pin audit-gated as
000620 set it. `usbguard-fork-drift` is the standing report before
any pull. The fork's direction is explicit in its FORK.md, written
for the record before the code: the popup becomes the ONLY insert
decision surface, the notification decision path is REMOVED
(decisions never live in the notification daemon), and prompts
fire only for UNDECIDED devices -- rule-governed replugs stay
silent, the 000619 noise doctrine now the fork's.

## Acceptance criteria

- [x] Given the fork carries the work, when a commit lands on
      `opensnitch`, then it passes their `make verify` gate and the
      DCO sign-off, and the pin moves only after audit -- the
      v0.2.1 to popup-shipped range audited in ONE deliberate move.
- [x] Given an unauthorized insert, when no existing rule already
      decides the device, then the fork's OWN popup window is the
      decision surface: device details (name, vendor:product,
      serial, port, interfaces), Allow for this session / Allow
      permanently / Block for this session, no preselected button
      (a stray Enter never decides), inline confirmation of the
      operator's own decision -- nothing applied until answered, an
      ignored popup changes nothing.
- [x] Given a dismissed popup, when devices still wait, then the
      tray menu offers a 'Decide pending (N)' line that summons
      the popup -- a path to the surface, never a substitute
      signal.
- [x] Given the live drive, when the popup is compared against the
      panel, then the comparison is fair on friction: the audited
      pin move also installs the project's convenience polkit rule
      for passwordless decisions by this user. The panel decides
      passwordless via wheel IPC; a popup that costs a password
      per decision loses before its design is judged. The
      tradeoff is the operator's accepted risk.
- [x] Given a device an existing rule already decides, when it
      replugs, then NOTHING prompts -- the dock replug stays
      silent.
- [x] Given the notification decision path, when the popup ships,
      then it is REMOVED -- no notification buttons, no
      notify-inserted / notify-offer-permanent keys; the
      notification daemon is never a decision surface. (Plain
      informational notices, if any survive review, are not
      decisions.)
- [x] Given the safety architecture, when the popup asks, then it
      carries the inherited limits: HID-declaring devices meet the
      confirmation, a locked session holds the popup until unlock,
      the recycled-id guard applies to late answers, polkit as
      today.
- [x] Given the fork is driven daily, when the operator LIKES the
      popup (the live verdict, not the code's), then the QML
      panel's legs (000619) retire via a supersede migration -- the
      GUI owns decisions and management, no seam.
- [x] Given the work is done, when the fork is public and stable,
      then the offer stands upstream as a courtesy, odds
      acknowledged low -- anything in it is theirs under MIT.

Out of scope: nothing on this machine changes until the popup ships
and wins the live drive -- the panel keeps the decision role, the
installed binary keeps its 000620 pin.

## Delivered (v1, 2026-12-28)

The live drive passed twice: first end-to-end (decisions written,
passwordless, the popup closing on its own), then the polished shape
(device icon, spinner-then-check feedback, Not now, undecorated and
floating by the windows.lua rule). The operator's verdict: "it
basically works the way I would like it to" before the polish,
"working great" after the final test.

- fork: funkybooboo/USBGuardGUI opensnitch tip 9034aab (pushed);
  nine commits, coverage 96.6%, all gates green
- pin: sources/USBGuardGUI moved v0.2.1 -> 9034aab, the one audited
  move this story promised
- desktop: GUI resident via the autostart entry; the popup undecorated
  and floating (windows.lua); the polkit passwordless rule installed by
  hand from root/etc (the operator's OpenSnitch-parity directive, blast
  radius argued on the record above)
- panel: 000619 superseded -- the QML panel retired with its watcher
  and handler; the GUI owns decisions and management, no seam
- upstream: the offer stands courtesy-only, as written above

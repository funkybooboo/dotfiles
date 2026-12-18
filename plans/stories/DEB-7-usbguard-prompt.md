# DEB-7: USBGuard prompts you in the panel, not the terminal

As the operator, I want a blocked USB device to open a centered
decision panel with clickable Allow/Keep buttons (OpenSnitch-style,
its own system -- not a notification), so that a device decision is
a one-click act in the middle of the screen instead of a trip to the
`usb` CLI.

**Status**: done

## Acceptance criteria

- [x] Given a device that lands blocked on insert, when the panel
      opens, then it shows the device's name, vendor:product, and
      serial with three buttons: Allow permanently, Allow this
      session, Keep blocked.
- [x] Given the panel dismissed or ignored (Esc, Enter, scrim click,
      or no interaction), when no Allow button is clicked, then the
      device stays blocked -- default-deny untouched.
- [x] Given "Allow permanently" clicked, when the choice lands, then
      `usbguard allow-device <id> --permanent` runs, the rule is
      written, and a confirmation banner follows. VERIFIED LIVE:
      the Nano's hand-removed rule came back as rule 245 with the
      same device hash.
- [x] Given the daemon unit (`usbguard watch --exec`) starts at
      login, then boot-time Present events and Update churn produce
      nothing -- only inserts, removals, and decisions surface.
- [x] Given the shell is dead, when a blocked insert arrives, then
      the handler falls back to the critical toast (same three
      choices, cannot expire).
- [x] Given the superseded passive notifier (000611), when 000619
      runs, then usbguard-notifier's service and nix package retire
      and the `usb` fish function remains as the CLI fallback.

# DEB-8: USBGuardGUI owns the USB boundary's whole surface

As the operator, I want the onyks-os USBGuardGUI (built from pinned
source) as the full USB device surface -- tray, device list, policy
editor, decisions -- so that the boundary is managed in one place and
the quickshell panel can retire.

**Status**: doing

## Acceptance criteria

- [ ] Given the audit-first rule, when the source is vendored, then
      it lives as the git submodule sources/USBGuardGUI pinned at
      tag v0.2.1 (the last cut release, matching the sigstore-signed
      assets), and setup.sh's 10b auto-roll EXEMPTS it -- the pin
      moves only after commits are audited.
- [ ] Given the first-pass audit on record (zero process spawns,
      zero network code, zero unsafe, no HTTP-client crate, benign
      dev-only build.rs; 161 transitive crates pinned via
      Cargo.lock, not individually reviewed), when the build runs,
      then it is `cargo install --path . --locked` from the pinned
      checkout (mise toolchain, the 000540 pattern) with a
      stamp-based rebuild on pin moves.
- [ ] Given the system legs, when 000620 runs, then usbguard-dbus
      is enabled (the one new root daemon, unavoidable for a dbus
      GUI) and polkit stays at the password-per-change DEFAULT --
      the shipped convenience rule is documentation only and is NOT
      installed.
- [ ] Given the session legs, when 000620 runs, then the launcher
      entry, hicolor icon, and compiled GSettings schema are
      deployed, and a systemd user unit starts `usbguard-gui
      --background` with the graphical session.
- [ ] Given the superseded quickshell decision legs (DEB-7, 000619),
      when 000620 runs, then usbguard-prompt.service, its handler,
      and both QML components retire; the `usb` fish function and
      the Ledger udev rule stay.
- [ ] Given the gate, when it runs live, then `usbguard-gui
      --diagnose` reports connected, the device list shows this
      machine's devices, and the full production decision works:
      the Nano's rule removed by hand, replug lands blocked, the
      GUI announces it, Allow goes through the hyprpolkitagent
      password prompt, and the rule is written back.

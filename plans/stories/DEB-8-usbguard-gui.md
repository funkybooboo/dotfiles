# DEB-8: USBGuardGUI owns the USB boundary's whole surface

As the operator, I want the onyks-os USBGuardGUI (built from pinned
source) as the full USB device surface -- tray, device list, policy
editor, decisions -- so that the boundary is managed in one place and
the quickshell panel can retire.

**Status**: done

## Acceptance criteria

- [x] Given the audit-first rule, when the source is vendored, then
      it lives as the git submodule sources/USBGuardGUI pinned at
      tag v0.2.1 (the last cut release, matching the sigstore-signed
      assets), and setup.sh's 10b auto-roll EXEMPTS it -- the pin
      moves only after commits are audited.
- [x] Given the first-pass audit on record (zero process spawns,
      zero network code, zero unsafe, no HTTP-client crate, benign
      dev-only build.rs; 161 transitive crates pinned via
      Cargo.lock, not individually reviewed), when the build runs,
      then it is `cargo install --path . --locked` from the pinned
      checkout (mise toolchain, the 000540 pattern) with a
      stamp-based rebuild on pin moves.
- [x] Given the system legs, when 000620 runs, then usbguard-dbus
      is enabled (the one new root daemon, unavoidable for a dbus
      GUI) and polkit stays at the password-per-change DEFAULT --
      the shipped convenience rule is documentation only and is NOT
      installed.
- [x] Given the session legs, when 000620 runs, then the launcher
      entry, hicolor icon, and compiled GSettings schema are
      deployed, the GUI opens ON DEMAND from the launcher as the
      manager (no tray daemon, no autostart -- the operator drove
      both shapes live and chose this split), and its insert
      announcements are off (notify-inserted=false).
- [x] Given the restored decision legs (000619, restored verbatim
      by 000620's final shape), when a device lands blocked, then
      the quickshell centered panel opens -- the operator-approved
      decision surface -- and the `usb` fish function and the
      Ledger udev rule stay as ever.
- [x] Given the gate, when it runs live, then `usbguard-gui
      --diagnose` reports connected, the manager window (launcher ->
      USBGuardGUI) lists this machine's devices and edits policy
      through the polkit prompt, and the full production decision
      works through the RESTORED PANEL: the Nano's rule removed by
      hand, replug lands blocked, the panel opens, "Allow
      permanently" writes the rule back. (Manager path proven live
      by the GUI session-allow; panel path proven live in DEB-7 with
      byte-identical restored code; the closing replug landed the
      Nano allowed, rule 248, same device hash.)

# DEB-6: Ledger Live on the desktop, the house way

As the operator, I want the Ledger hardware-wallet companion app
(Ledger Wallet / Ledger Live, for my Nano S Plus) installed through
the dotfiles tier ladder, so that any fresh machine converges to a
working wallet setup without hand-installing from Ledger's CDN.

**Status**: doing

## Acceptance criteria

- [ ] Given the tier ladder (no AUR, no flatpak for this app), when
      the install lands, then it rides migration 000618 via the nix
      tier (`ledger-live-desktop` from the pinned flake) -- because
      Ledger Live is AUR-only in the Arch world and Ledger's own CDN
      is not a tier-2 source.
- [ ] Given the Nano S Plus plugged in, when the udev rule is
      deployed (root/etc/udev/rules.d/20-ledger.rules), then the app
      sees the device (no "connect your device" loop) -- after the
      one-time USBGuard blessing (`usb` -> allow-device --permanent).
- [ ] Given a completed migrate run on a fresh machine, when the
      application launcher opens, then a "Ledger Wallet" entry is
      present and launches the app (the tracked desktop entry links
      into ~/.local/share/applications, the 000546 pattern, pointing
      through the stable ~/.nix-profile symlink).
- [ ] Given `tools/lint.sh` runs, when the 000618 notes entry, count
      line, and range table are checked, then the docs agree with the
      migration tree.

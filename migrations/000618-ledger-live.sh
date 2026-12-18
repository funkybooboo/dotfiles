# 000618-ledger-live.sh -- Ledger hardware-wallet companion app
# Installs: ledger-live-desktop via the NIX tier (the operator's Nano
#            S Plus needs its desktop app). Not in Arch's official repos
#            (AUR-only, excluded by policy); Ledger distributes through
#            its own CDN, not GitHub release assets with published
#            checksums, so tier 2 cannot serve it and nix is the first
#            legit tier. nixpkgs wraps Ledger's own AppImage (MIT,
#            5 maintainers); flake pin resolves 4.32.0, binary-cache
#            dry-run-verified (3 tiny local wraps + a 416 MiB fetch).
# Deploys:  /etc/udev/rules.d/20-ledger.rules (Ledger's canonical udev
#            rules -- without them the wallet is invisible to the app;
#            uaccess grants the seated user, no group membership needed)
# Links:   ~/.local/share/applications/ledger-live-desktop.desktop --
#            nix profile does NOT expose a package's desktop entries to
#            the session (nothing copies them to ~/.local/share/applications
#            and the launcher scans only the standard XDG dirs), so the
#            entry is tracked and linked here, the 000546 pattern. Exec and
#            Icon point through the STABLE ~/.nix-profile symlink -- never
#            a /nix/store path, which changes on every version bump (the
#            99-uinput lesson). --no-sandbox is upstream's own flag (the
#            package's entry uses it; electron sandboxing breaks inside
#            appimageTools' bubblewrap-free wrap).
# Note:    USBGuard (000608) intercepts the Nano before udev ever sees
#            it: the first plug-in pops a notification and lands blocked.
#            Bless it once with `usb` -> `usbguard allow-device <id>
#            --permanent`; after that the uaccess rule above takes over.
# Gate:     run `ledger-live` from a launcher -> the app opens -> plug
#            the Nano S Plus -> allow it via `usb` -> the app recognizes
#            the device (no "connect your device" loop).

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "ledger-live"

install_nix .#ledger-live-desktop

link_file "$DOTFILES_HOME/.local/share/applications/ledger-live-desktop.desktop" \
  "$HOME/.local/share/applications/ledger-live-desktop.desktop"

# Refresh the desktop database so launchers notice the new entry
# immediately (000546's pattern); absent binary means nothing to do.
if command -v update-desktop-database &>/dev/null; then
  update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
fi

deploy_etc_file "$DOTFILES_ROOT_ETC/udev/rules.d/20-ledger.rules" \
  "/etc/udev/rules.d/20-ledger.rules" 644

if sudo udevadm control --reload-rules 2>/dev/null; then
  ok "udev rules reloaded"
else
  _add_warning "udevadm control --reload-rules failed -- reboot to pick up the ledger rule"
fi

# Re-trigger hidraw so a device already plugged in gets its permissions
# without a replug; harmless when nothing is connected.
if sudo udevadm trigger --subsystem-match=hidraw 2>/dev/null; then
  ok "hidraw re-triggered"
else
  _add_warning "udevadm trigger failed -- replug the wallet if it is connected"
fi

ok "ledger-live"

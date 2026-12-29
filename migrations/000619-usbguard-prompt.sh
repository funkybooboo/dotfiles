# 000619-usbguard-prompt.sh -- actionable USBGuard prompts (DEB-7)
# SUPERSEDED 2026-12-28 (DEB-9): the USBGuardGUI fork's OWN popup won
#            the live drive and owns every insert decision (000620's
#            v1 pin); the QML panel, its watcher and its handler are
#            retired. The GUI is autostarted and resident; this
#            migration now only sweeps the retired legs so no machine
#            carries a second decision surface. History: this shape
#            first replaced the passive notifier (000611) in DEB-7,
#            was retired-then-restored once (DEB-8, the live
#            comparison), and now retires for good -- both reversals
#            are on the record in docs/operator/migrations.md.
# Keeps:   the 000611 retirement (the passive notifier stays dead:
#           with decisions gone from the shell, banners are the
#           GUI's, not a daemon's).
# Sweeps:  usbguard-prompt.service (disabled; the watcher and its
#           spool die with it), the handler ~/.local/bin/
#           usbguard-prompt, and the QML pair Usbguard{,Prompt}.qml
#           (deleted from the tree with this change, the shell.qml
#           wiring with them). Restart quickshell after the sweep
#           (the "X is not a type" trap, hyprland.md): a live shell
#           keeps its loaded types until restart, so sweeping under
#           a session is safe -- the panel simply never opens again.
# Note:    default-deny is untouched: the popup that replaces the
#           panel keeps the same law -- a dismissed or ignored
#           prompt leaves the device blocked, and only an explicit
#           Allow button ever allows.
# Gate:     systemctl --user is-enabled usbguard-prompt.service
#           reports dead or not-found; the three paths are gone;
#           000620's gate (an undecided insert presents the popup)
#           covers the successor.

[[ -n "${_COMMON_LOADED:-}" ]] || source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

section "usbguard prompt (superseded)"

# The passive notifier stays retired: one decision surface, and it is
# the GUI's now.
disable_user_service "usbguard-notifier.service"
remove_nix usbguard-notifier
unlink_stale "$HOME/.config/systemd/user/usbguard-notifier.service"

# The panel's own legs: the fork's popup owns decisions (DEB-9).
disable_user_service "usbguard-prompt.service"
unlink_stale "$HOME/.config/systemd/user/usbguard-prompt.service"
unlink_stale "$HOME/.local/bin/usbguard-prompt"
unlink_stale "$HOME/.config/quickshell/Usbguard.qml"
unlink_stale "$HOME/.config/quickshell/UsbguardPrompt.qml"

ok "usbguard-prompt (superseded)"
